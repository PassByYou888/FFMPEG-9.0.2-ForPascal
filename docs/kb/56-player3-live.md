# Z.FFMPEG.Player3.pas - live sources: stall, break, reconnect

A file never stalls, never changes its timeline and never disappears, so the
first version of the Player3 clock was only correct for files. A UDP mpegts feed
does all three, and every one of them broke the clock in a different way. This
note records what was measured, what was rewritten and what the numbers are now.

Everything below was produced on this machine with `ffmpeg 9.0.2` pushing
`1280x720 h264 25 fps + AAC 44.1 kHz stereo` to `udp://127.0.0.1:12345`,
`-g 50 -keyint_min 50 -tune zerolatency -muxdelay 0 -muxpreload 0`, and a
headless harness that prints one line per second:

```
master  media clock        vPTS  newest decoded picture
shownPTS last frame shown  aPTS  newest sound fragment fed
av      Shown_PTS - Shown_Master at the moment the frame was shown
gap     clock - newest sound fragment   qv/qa  queue depths
drop    dropped picture frames / sound fragments
silent  frames the card filled with silence
brk     timeline re-anchors   reconnects  container reopens
```

## Defects measured before the rewrite

Scenario: kill the pusher at t=10 s, restart it 8 s later.

1. `av_read_frame` had no timeout and no interrupt callback: it blocked
   **7093 ms** and the caller could not close the player.
2. The card kept spinning on silence (`silent=294946`, `underrun=619`) while the
   master clock walked to 15.5 s and the media stayed at 8.8 s.
3. After the source came back the new timestamps started at 0 while the clock
   sat at 19.5 s: `av = -19.4 s` for good, one frame per second on screen, the
   sound never decoded again (the new PMT gave the tracks new PIDs, which the
   old container handle could not map).

## The demux half

* `avformat_alloc_context` + an `interrupt_callback` whose opaque points at an
  abort flag, so both `avformat_open_input` and `av_read_frame` can be stopped.
  A plain 32 bit store is used for the flag (`InterlockedExchange` is not
  available in this unit) and the value is written before the read of the flag
  in the callback, so the writer never has to take a lock.
* Live options: `rw_timeout`/`timeout` = 3000 ms (`C3_Live_Read_Timeout_Ms`),
  `overrun_nonfatal=1`, `probesize=3000000`, `analyzeduration=3000000`.
  The probe window **must** cover a whole GOP, otherwise the join lands between
  two IDRs, no SPS/PPS is seen, the decoder refuses to open and the picture
  never appears.
* `buffer_size` is 512 KB for live and 8 MB for files. Eight megabytes at
  2.5 Mbit/s is twenty seconds of the *previous* stream: after a reconnect the
  old timeline kept arriving for seconds and the player looked insane. Half a
  megabyte is under two seconds.
* `OpenURL` is a retry loop (4 attempts, 400 ms apart) that also rejects a
  container which claims a video track while the video decoder has no usable
  geometry - a mid-GOP join can produce exactly that.
* `Reopen` (clear abort + open) and `Flush_Decoders` (per stream
  `avcodec_flush_buffers`, `Drained`/`Sent_EOF`/`Key_Seen` cleared).
* A live read failure is **not** drained: draining would leave every decoder
  finished, so the caller gets `dsError` and is expected to reopen.

## Waiting for a key packet

A live join lands in the middle of a GOP. An h264 decoder fed slices without
their parameter set prints `non-existing PPS 0 referenced` for every slice and
throws all of them away until the next IDR - measured as the first 1.5 s of a
broadcast having no picture at all (the old demo reported `shown=0` at t=1.0).

`ReadFrameInternal` now holds back video packets until one carries
`AV_PKT_FLAG_KEY` (`TCodec_Stream_.Key_Seen`), which costs at most one GOP and
starts on a frame the decoder can use. `Key_Skips` gives up after 500 packets so
a container that never sets the flag still plays. `Flush_Decoders` clears
`Key_Seen`, so the packets after a break are gated again.

With the gate in place the measurement is `shown=16` at t=1.0 s and
`drop=0/0`, i.e. the picture starts immediately.

libav's own log (`av_log_set_level(0)`) is muted in the constructor: those lines
describe libav's *probe* of a mid-GOP join, not the playback, and a player must
not copy a dependency's console chatter into the application's stderr. Anything
worth knowing is reported through `DoStatus`.

## The clock half, rewritten

One clock, expressed in the media time base of the source, owned by the card
while it plays:

```
clock = FAudio_Base_PTS + FMediaFrames / sample_rate      (card running)
clock = held                                             (sound expected, card not started)
clock = wall                                             (no sound track, or no card)
```

* **`FMediaFrames`, not `FFrames`.** `Played_Seconds` counts every frame the
  backend asked for, silence included. A starved card therefore advanced the
  clock past the source and every frame that arrived afterwards looked late:
  measured `av=-0.19 s`, 25 frames per second dropped, one frame per second
  shown, permanently. Only bytes that carried sound move the media clock now;
  `Played_Seconds` is kept for endpoint liveness only.
* **The clock holds while the card is starting.** A wall-driven clock during
  start-up drifted exactly by the start-up time (measured 1.0 s), which then
  needed another re-anchor to repair.
* **A sound prebuffer.** `Try_Start_Audio` waits until 0.45 s of sound is queued
  (`C3_Audio_Prebuffer`). Without it the card starts at the very edge of the
  source, the clock is pinned to the newest packet and any jitter makes the
  picture late (measured `av=-0.21 s`); with it the steady state is
  `av = 0.000 .. -0.020 s`.
* **Timeline breaks are confirmed before they are obeyed.** A jump back of more
  than 0.30 s or forward of more than 2.00 s starts a *candidate*; three
  fragments in a row within 1.0 s of it prove a new timeline
  (`C3_Cand_Hits`), and only then `Re_Anchor` stops the card, clears both
  queues, flushes the decoders and anchors at the first new timestamp. Without
  the confirmation, two streams muxed onto one socket produced **950 re-anchors
  in 20 s**, alternating between 0 s and 64 s.
* **Media is the truth in a live stream.** A sound fragment behind the clock by
  more than 1.0 s (`C3_Live_Resync`) moves the *clock back to the fragment*
  instead of dropping the fragment: dropping forever cannot converge while both
  advance at the same rate, which is exactly the "silence for ten seconds and a
  9.35 s offset at the end" that was measured. In file mode the fragment is
  dropped, because a file has no edge to catch up with.
* **A picture seconds ahead is skipped, not waited for** (`C3_Live_Max_Lead`),
  and the last queued frame may be dropped too: it can be the only thing left of
  a dead timeline and would otherwise block the clock forever (measured as a
  frozen picture while `qa` climbed to 123).
* `Attach_Player` is mandatory after `Reopen`: it rebuilds the raster and audio
  transforms, re-reads `Current_Video`/`Current_Audio` and resets the clock.
  Reusing the old sync object against a reopened container leaves the stream
  records dangling.

## What the numbers are now

- **live, steady 15 s** — `av = -0.004 .. -0.024 s`, `drop 0/0`, `silent 0`, 25 fps, `gap -0.50 s`
- **live, pusher killed 1.5 s** — one break, picture freezes 2 s (the source is away), then `av <= 0.020 s`, `drop 50` (all inside the break), `silent 0`
- **live, killed 6 s (beyond the read timeout)** — read blocked 3657 ms -> `live read failed` -> `reopened 1280x720` -> `sync attached (video=True, audio=True)` -> `av = 0.000` for the next 12 s, `reconnects=1`
- **file 1280x720 23.976** — `av = -0.008 .. 0.000 s`, `drop 0/0`, `silent 0`
- **file 640x480, no audio track** — wall clock, 24 fps, `av = -0.010 .. -0.004 s`
- **file 1080x1920 30 fps, 44.1 kHz** — `av = 0.000 .. -0.010 s`, `drop 0/0`
- **two pushers on one socket (fault injection)** — no re-anchor storm: candidates never confirm, fragments are dropped
- **live 30 s, no break** — `av <= 0.011 s`, `drop 0/290` (audio fragments only), `silent 0`, 24.7 fps
- **live, pusher killed 1.2 s and restarted (new timestamp base)** — `timeline stepped back 6.094 s` -> reopen in 1.9 s -> `av 0.0 ms`, `maxAV 0.424 s`, `breaks 1`, `reconnects 1`

`maxAV` still records 0.16 to 0.19 s in the reconnect scenarios: that spike is
the moment the clock is re-anchored while the old picture is still on screen,
not a steady error. The per-second lines after the event are the honest measure.

## When the timeline cannot be trusted

A live source that is restarted (encoder killed and started again) comes back
with a timestamp base that begins at zero. Three things follow from that, and
all three were measured, not guessed.

**The picture must not be re-anchored in place when the step is large.** Adding
`Skip_Stale` - a filter that compared each packet PTS against the current
timeline and threw the old ones away - did not work: the mpegts demuxer hands
packets out *reordered by timestamp*, so the tail of the old stream (PTS 7.9)
and the new stream (PTS 0.0) arrive interleaved and no PTS window can separate
them. A first run of that filter threw away 271 packets and then gave up. The
mechanism was removed; do not reintroduce it.

**Reopening the socket is the clean cure.** A new container starts from a
single timeline, and `Attach_Player` rebuilds everything that depended on the
stream records. Measured: `timeline stepped back 6.094 s: the session needs a
reopen` -> reopen in 1.6-2.0 s -> `reconnected #1` -> `av = 0.0 ms` for the
rest of the run.

**`Needs_Reopen` is the signal to the caller.** `TFFMPEG_Player_Sync_Tool3`
raises it (and never clears it on its own - `Attach_Player` does) on any of
three conditions:

* a live timeline steps back by `C3_Reopen_After_Jump` (2 s) or more inside
  `Re_Anchor` - a restarted source, not jitter;
* a second break lands inside `C3_Break_Storm_Window_Ms` (3 s) of the first;
* the presented frame stays more than `C3_Lock_Lost` (1 s) away from the clock
  for `C3_Lock_Lost_Ms` (600 ms) - the last resort, for the case where the
  demuxer keeps feeding an old timeline the first two rules cannot see.

The caller loop treats the flag exactly like a lost source (`eof := True`), so
the existing reopen path runs. Without the flag a short break recovered in
3.5 s but showed a 2.7 s error meanwhile (`maxAV` 2.777 s); with it, the same
break recovered with `maxAV` 0.424 s and `av` at 9 ms afterwards.

**A wall clock must freeze, not clamp, over a hole in the media.** After a
re-anchor the first new timestamp arrives late (the decoder has to be fed from
a keyframe). A clock that keeps running on wall time crosses the hole, and
`av` shows -2.7 s until something else rescues it. `Clock_Time` therefore stops
advancing `FClock_Media` while `now - FLast_Media_Tick` exceeds
`C3_Starve_Freeze_Ms` (250 ms) on a live source; a clamp at a fixed lead would
leave a permanent 0.7 s bias instead.

## Machines without a playback endpoint

`ma_device_init` **never returns** on a WASAPI machine that reports zero
playback endpoints - not an error, just a hang (measured: a bare probe sat in
the call for 10 s and had to be killed). `Prepare` therefore creates the
context, calls `GetDevices`, and when the count is zero and the backend was not
forced to `ma_backend_null`, it gives up at once:

```
MiniAudio: context ready in 0 ms (backend WASAPI)
MiniAudio: 0 playback endpoint(s) reported (result=0)
MiniAudio: no playback endpoint on this machine, the sound is off
sound device prepared
```

`Sound_Ready = False` and `Backend = 'none'`; the sync object then runs on the
wall clock and the video path is unchanged. This is the honest behaviour for a
headless environment, and it is what the UI reports (`backend: none / live`).

## Constants

```
C3_Live_Read_Timeout_Ms = 3000   C3_Jump_Back   = 0.30   C3_Jump_Fwd    = 2.00
C3_Audio_Late           = 0.15   C3_Live_Resync = 1.00   C3_Cand_Window = 1.00
C3_Cand_Hits            = 3      C3_Audio_Prebuffer = 0.45
C3_Live_Max_Lead        = 2.00   C3_Max_Audio_Lead  = 10.0 (file)
C3_Show_Margin          = 0.005  C3_Late_Drop       = 0.20
C3_Stall_Release_Ms     = 500    C3_Audio_Restart_Ms = 750
C3_Starve_Freeze_Ms     = 250    C3_Break_Storm_Window_Ms = 3000
C3_Lock_Lost            = 1.00   C3_Lock_Lost_Ms    = 600
C3_Reopen_After_Jump    = 2.00
```

## Pitfalls worth remembering

* A player loop must **present first and read second**. Deciding on
  `Audio_Lead_Seconds` alone means almost never calling `Update` in a live
  stream (the card is fed at the source edge), and the picture then runs at one
  frame per second behind a queue that is always considered stale.
* The card's callback must not count silence as media, and the sync side must
  not use `Played_Seconds` for the clock.
* `avcodec_flush_buffers` clears the decoder, not the demuxer: packets of the
  old timeline still sitting in the socket/AVIO buffer keep arriving. That is
  why the socket buffer size is part of the sync story.
* `AVERROR_EXIT` is the abort path and must stay silent; a live `dsError` must
  not drain.
* Do not filter stale packets by PTS on an mpegts live stream: the demuxer
  reorders by timestamp and both timelines leave it interleaved. Reopen the
  socket instead, and let the demuxer start from one base.
* A screenshot taken from the screen must raise its own window to
  `HWND_TOPMOST` first. A tool window on top of the demo is copied over the
  video and the shot looks like a black picture - that cost one wrong diagnosis
  (`ui_2` looked empty while `shown=245` and the log said `av 0.0 ms`).

## Demo

`<demos>\ZAI_Demo\_177_ffmpeg_miniaudio_LiveStream` - FMX designer form, one worker
`TCompute` thread, source address in `<exe>_url.txt`, `_run.log` and
`_screen.png` beside the exe, `-ui` drives play / window resize / stop and
writes one screenshot per step. `-auto:<seconds>` runs headless and closes.

The log is written line by line as it happens (`Log_Line` appends and flushes),
not once at close: a demo whose log is only written on shutdown shows an empty
file exactly when it hangs, which is the failure it was supposed to explain.

Verified on this machine (no playback endpoint, so `backend: none` and the wall
clock drive the picture):

* `-ui` with the pusher killed 1.2 s after start: step 1 `a/v 2.0 ms`,
  step 2 `a/v 0.0 ms` after `reconnected #1`, step 3 window 1360x880 with the
  layout intact, `play done: shown=245 dropped video=10 audio=2 silent=0
  breaks=1 reconnects=1`.
* The audio path itself is **not** verified on this host: the environment exposes zero
  WASAPI endpoints and the sound is reported off. `silent frames: 0` and a
  rising audio PTS only prove that audio fragments keep arriving; they do not
  prove what a real card would sound like.

---

## Frame level accounting: proving sync without a sound card

The host used for all of this has zero WASAPI render endpoints, so "does it
sound right" cannot be answered here. The answer used instead is frame to
frame: both tracks carry a media timestamp, and the distance between the two
newest ones is a number that needs no card at all.

Added to `TFFMPEG_Player_Sync_Tool3`:

    Audio_Input_PTS      = FAudio_In_PTS   newest sound fragment accepted
    Video_Input_PTS      = FVideo_In_PTS   newest picture accepted
    Data_Lag_Seconds     = Audio_In - Video_In, -1 before both were seen
    Get_Audio_Play_PTS_  = FAudio_Base_PTS + AudioTrans.Media_Seconds
    Audio_Measured       = the value above comes from a real card
    Audio_Running        = the track is being consumed (card or null clock)

`Data_Lag_Seconds` is the useful one. On a 720p 30 fps film it sits between
-0.010 and -0.045 s for 158 s: the two tracks stay one frame apart, which is
what "in sync" means at frame level. It also stays flat through a live
reconnect (0.10 .. 0.14 s on mpegts), because a re-anchor moves both sides.

`Audio_Measured` is deliberately honest: without a card the play position is
the wall clock, so `Get_Audio_Play_PTS_` falls back to `Clock_Time()` and the
flag says False. A number produced that way may be reported, but it must not
be called a measurement.

## The null clock is not a clock

Two corrections, both forced by measurement:

* `Prepare` used to give up when the backend reported no endpoint, which left
  `Media_Seconds` at 0 and the sound queue never consumed. It now disposes the
  WASAPI context and rebuilds on `ma_backend_null`, so fragments are consumed
  and `Media_Seconds` really advances. `Sound_Ready=False`, `Backend='Null'`,
  `Null_Clock=True`.
* The null backend runs off the OS timer and was measured 3 % slow (13 s of
  media in 13.4 s of wall time). Two hours of film would drift by three and a
  half minutes. So `Try_Start_Audio` now sets
  `FAudio_Clock := FAudioTrans.Sound_Ready or FForce_Device_Clock`: only a real
  card owns the clock, the null device only consumes.

## Periodic drift inspection (the safety net)

`Check_Drift` runs at the end of every presentation and does work once every
`C3_Drift_Period_Ms = 3000`:

    C3_Drift_Soft  = 0.060   above this the clock rate is slewed
    C3_Drift_Hard  = 0.250   above this the clock is set to the sound position
    C3_Slew_Window = 2.0 s   time allowed to remove a soft error
    C3_Slew_Max    = 0.04    4 % clock rate change, invisible to the eye
    C3_Lead_Drift  = 0.080   buffer depth drift tolerated with no card

With a real card: `err = Shown_PTS - Audio_Play_PTS`; a soft error changes
`FClock_Rate` so the error is removed over two seconds, a hard error moves
`FClock_Media` outright. `Drift_Fix_Num` and `Drift_Worst` report what was
done, and the demo shows them.

Without a card the inspector only diagnoses. An attempt to close the loop on
`Audio_Lead_Seconds` was measured to feed back: on 1080p HEVC the decoder falls
behind, the sound queue thins out, the loop reads that as drift and slows the
clock, which starves the queue further (clock pulled to 80 %). It now keeps
rate at 1.0 and prints once:

    sound buffer is ... off its start: the picture is not keeping up with the
    source (decode or render bound)

## Two real faults found by the same measurements

* **Dropped audio looked like a timeline jump.** Discarding an audio fragment
  because the queue was over its cap left `FAudio_In_PTS` pointing at the old
  fragment, so the next one looked like a jump, `Re_Anchor` fired repeatedly
  and 1080p HEVC ran at `breaks=6` with the clock dragged to 80 %. The discard
  branch now sets `FAudio_In_PTS := PTS_` without touching the base.
* **Live start deadlock.** The media hole froze the clock, the queue filled to
  16 pictures, reading stopped, and nothing ever moved: `shown=0` forever. The
  freeze condition now also requires both queues to be empty. After that the
  first line is `avErr 0.0000` from t=5 s.

## Pause has to stop the device, not only the clock

The first version froze the clock and stopped reading, but left the device
running. It kept playing silence, `Media_Seconds` crept forward, and every
resume started about 10 ms off (`a/v -17.3 ms` before the pause, `-27.3 ms`
after; `silent` jumped by 85 000 frames during a 2.4 s pause).

`Suspend` stops the device but keeps the queue and the offset inside the
fragment; `Resume_Play` starts it again without resetting counters. After that
`silent` stays 0 through a pause and the error moves by 4 ms instead of 10.

## End of file must freeze, not run on

Left alone, a finished file kept the worker spinning: the clock walked to 176 s
while the picture stood at 158 s, `a/v -17.7 s`, and the device played
`silent=554 783` frames of nothing. The worker now breaks out on
`eof and both queues empty`, calls `Pause` (clock frozen, device quiet) and
leaves the last picture on screen. A viewer who watched a whole film sees its
final frame and `end of file` in the status line.

## FMX shutdown: three fixes that were needed together

A self test that never returns is worse than a crash, and three separate
problems produced exactly that:

1. Logging through `FLog_Lock` after it had been freed: access violation on a
   nil critical section. The log line is written before the lock dies.
2. `Stop`/`Free` order in the form destructor while FMX still repaints: the
   paint handler and the timer are unhooked, and `raster` / `dIntf` are nil
   checked in `pbPaint`, before anything is released.
3. Closing the last form did not end `Application.Run`, and setting
   `caFree` together with `Application.Terminate` left the run time closing a
   form that was already gone (runtime error 217 at shutdown, roughly one run
   in two). The working combination is: `Action := TCloseAction.caFree` alone,
   no `Terminate`, and the style data module created **before** the main form
   (the form resource names its style book). With that, 8 runs in a row exited
   with code 0.

Anything that reports through the Z status system needs
`AddDoStatusHook(self, DoStatus_backcall)`; without it the worker talks into
the void and a failed run leaves an empty log.

## Measured with this build

    720p H264 30 fps, 158.3 s, played to the end (the -178 demo, -auto:175)
        shown=4748, drop 0 video / 4 audio (first fragments at start),
        a/v error within +-3 ms at every sampled second,
        frame queue lag within +-45 ms, drift fixes 0, breaks 0,
        final frame kept, clock frozen at 158.2 s
    1080p H264 30 fps, 12 s: 32.6 fps decoded, a/v 36 ms, drop 0, silent 0
    1080p HEVC 30 fps, 6 s: 28 fps decoded, a/v -836 ms, lag 1020 ms,
        demo status shows "decode cannot keep up" in orange
    1080x1920 portrait, 6 s: 30 fps, a/v 20 ms
    no audio track, 6 s: 24 fps, dataLag -1, everything else normal
    live udp mpegts 1280x720, 34 s with a 3 s line cut at t=9
        a/v 0.0000 through the whole run, breaks 1, reconnects 1,
        reopen_fail 0, max a/v 30 ms, drop 15 video / 5 audio (queue reset)

## Seek: an anchor and wait design needs five pieces

A player that owns the clock with three layers (demux, clock, device) cannot
simply call av_seek_frame and carry on. Five things were needed before a jump
landed on the requested second instead of a key frame:

1. Move the demuxer on both tracks. `Seek_To` uses the video stream's time base
   and `av_seek_frame(..., AVSEEK_FLAG_BACKWARD)`, then flushes both decoders and
   unrefs the packet held by the read loop, so the next read starts at the new
   position. A live source refuses the call outright: there is nothing to seek.
2. Freeze the clock while the new position loads (`FSeek_Settle`). Otherwise the
   clock has already walked while the decoder crosses key frame -> target and
   every frame of that walk is shown late, in a burst.
3. Allow the queue to be emptied during the settle. The normal rule - never drop
   the last queued frame, or the window goes black - is wrong here: during a seek
   those frames are exactly the ones that must not be shown. `late` also shrinks
   to one frame (0.02 s) so the landing is the requested picture, not a fifth of
   a second earlier.
4. Reset the presentation baseline (`FShown_PTS`, `FShown_Master`) to the target.
   Left at the old position, the first diagnostic line after the jump reads a
   -96 s error and looks like a broken decoder.
5. Release the hold from the top of the update loop, not from the branch that
   swaps a picture. While the hold is on the clock stands still, so no picture
   is swapped, so a release test living in that branch deadlocks itself until
   the timeout - measured as a still picture for the whole three seconds.

Release conditions differ by machine, and one condition is not enough:

    with a card    device is playing, or its played counter moved
    no card        the picture queue starts at the requested place and holds
                   at least 12 frames (0.4 s); the Null backend never reports
                   playing, and waiting for it froze the clock (measured)
    all            the settle timeout (3 s) as the backstop

Releasing too early is visible: with two frames of buffer the picture trailed
by 453 ms for a second after a jump, because the demuxer had landed on a key
frame three seconds earlier and the decoder was still walking forward.

## Seek does not lie to the status line

Right after a jump the window is legitimately behind: the decoder has to cross
the key frame gap. A player that counts that as "decode cannot keep up" cries
wolf on every drag. Hold the diagnosis for 2.5 s after the last release of the
bar; the real fault, a decoder that stays behind for the whole film, still shows.
    720p H264, jumps 12.9 -> 110.8 s: landed 110.8 s, a/v 0.7 ms after settle,
        hold released after 0.7 s, 83 pictures dropped crossing the key frame gap

## Two shutdown and screenshot traps found while adding seek

Closing the last FMX form normally ends the message loop. Twice in the
unattended runs of a whole film (158 s played, then Close from a timer) the
window and every object were destroyed, the destroy lines were on disk, and the
process stayed alive: Application.Run never returned, so the dpr never reached
its Halt, and asking the application to terminate did not end it either. What
covers that case is a watchdog thread armed in OnClose: after eight seconds, if
the process is still alive, it ends itself. Eight seconds, not two - a normal
shutdown finishes in milliseconds, and acting too early while the unit
finalization of the graphics stack is still running cost a self test its exit
code (0xC0000005 instead of 0).

A window that grew while it sat in the background keeps its old surface until
the compositor presents again. A screen copy then shows the picture stopping at
the old width with black beside it, which reads as a broken layout. It is not:
ClientWidth, the video box, the info column and the status bar all had the new
sizes (measured: client 1388x862, video 1098x636, info 290x636). The fix for the
screenshot is Invalidate plus a longer pause (800 ms) after raising the window,
not a layout change.

Rule of thumb: when a resize or a close looks wrong, print the numbers first.
ClientWidth, each child's Width/Height, and the window rect tell layout faults
and presentation faults apart in one line of log.

## Halt does not skip finalization

The exit path of the demo once read "unit finalization is skipped on purpose"
and called Halt(0). That comment was wrong: Halt runs the finalization sections
like any normal return, and with the form already released those sections
faulted - measured exit code 0xC0000005 (2147483647 - 1073741819 as a signed
value), and the run log ended at "destroy: inherited done", never reaching the
dpr's own closing lines. ExitProcess(0) ends the process at that statement. The
log needs nothing from finalization: every line is appended when it is written.

    before   Halt(0)          exit code 0xC0000005, log truncated
    after    ExitProcess(0)   exit code 0, "--- exiting ---" on disk

## The sound-card deadlock: queue full -> read stops -> card plays silence

Only a machine with a real playback endpoint could reproduce the reported
stall, and it is a closed loop of four steps:

    picture queue full (24 frames)
      -> the reader stops reading
      -> the card has no new sound and fills silence
      -> the media clock (device branch: base + frames that carried sound)
         freezes, because silence is counted in FFrames but not in FMediaFrames
      -> the picture side waits for the clock to advance, so nothing consumes
         the queue
      -> the queue stays full, forever

The old stall detector watched Played_Seconds, which keeps rising during
silence, so it never fired. Fixes, all three, in this order of importance:

1. Reader decoupled from the picture queue. It keeps reading while the queue is
   below a hard limit (48 frames), and keeps reading past the soft limit (24)
   whenever the audio lead is under 0.2 s. Frames beyond the hard limit are
   decoded and dropped, counted, never fed to the picture queue.
2. Audio-starvation watchdog in the library (C3_Audio_Starve_Ms = 500). When
   Media_Seconds has not moved for half a second while the device reports
   playing, the clock is handed to the wall (FAudio_Starve_Wall) and a status
   line names the event. The watchdog never releases on its own.
3. Clock hand-back. When sound flows again and the player is anchored, the
   device clock is re-based: base = Clock_Time() - Media_Seconds, so the media
   position is continuous across the hand-back instead of jumping.

    measured, forced device clock, 0.9 s of sound starved:
        clock ran on the wall 8.477 -> 9.04 s, re-anchor absorbed the rest
    measured, forced device clock, 8 s of sound starved (extreme):
        clock jumped 20.1 -> 53.3 s on recovery; the queued audio was 33 s
        long. This only happens when a test starves the sound for seconds on
        purpose; with the reader fix the lead never drains that far.

## Close cost: watch the worker's own flag, not TCompute.TotalTask

Timing a close showed 1.8 s spent in the close path. The screenshot was only
0.5 s of it: TCompute.TotalTask stayed above zero for about a second after the
worker's last line, because the pool drops the count when it reaps the task.
The form now waits on FWorker_Done, a flag the worker raises as its very last
act after releasing the player and the sync tool; the raster is safe to free
the moment the loop ends.

    before   wait on TotalTask      close 1.55 s
    after    wait on FWorker_Done   close 0.63 s

## Screenshot wait is per call site, not a constant

Cutting the fixed 800 ms wait to 120 ms fixed the close cost but broke the
resize screenshot: the window grew and the right-hand strip was still black
because the new surface had not been presented. The wait belongs to the call
site - 800 ms after a resize, 120 ms on close where nothing new is shown. A
single constant cannot serve both.

Start-up, measured on this machine (no sound card), with one log mark per dpr
stage: process start -> message loop under 2 ms, first form log 0.39 s later
(FMX builds the form and applies styles before it shows), first presentable
frame another 0.89 s, file open 15 ms. The 0.89 s is FMX's own first-frame
cost, not this code.


## The picture froze while the sound played on

Symptom from a machine with a real card: after a while the picture stops on a
frame while the sound keeps playing. Root cause, in the library:

    FClock_Media := FAudio_Base_PTS + FAudioTrans.Media_Seconds

Media_Seconds only counts frames the device callback actually filled with
sound, so a card playing silence froze the media clock; the picture waited for
a clock that never moved, the queue filled, reading stopped. The fix makes the
clock run on frames the device has played, silence included:

    FClock_Media := FClock_Base_PTS + FAudioTrans.Played_Seconds

Played_Seconds is what the card asked for, so it advances with the wall clock
no matter what the source delivers. The starvation watchdog no longer switches
to the wall clock - it only logs "sound starved ... the clock keeps running on
played frames".

## A timestamp jump must not re-anchor a file

After a hole the next sound fragment carries a timestamp seconds ahead. The
re-anchor path took it as a new timeline and pulled the clock (and the picture)
along with it - measured as "timeline re-anchored at 9.870 s, was 8.840 s".
Files now accept the jump as input (FAudio_In_PTS := PTS_) and let the late
rule decide; only a live stream re-anchors, and only after Confirm_Jump has
read the same timestamp three times. Confirm_Jump itself was a trap: sound
timestamps advance a few ms per frame, so "three identical reads" never
happened and the sound after a cut was dropped forever.

## The read gate must measure where reading has reached

Audio_Lead_Seconds used FAudio_Fed_PTS, the position already handed to the
device. Frames dropped before feeding never moved it, so the gate never closed
and the reader ran to 88 s of input while the clock stood at 13 s; the memory
guard then dropped every fragment as early and the sound never returned. The
gate now uses FAudio_In_PTS when any input has been seen, and falls back to
FAudio_Fed_PTS before that.

## Two bases: sound content and clock

FAudio_Base_PTS (where the sound content starts) and FClock_Base_PTS (where the
clock counts from) are equal in a healthy run and part company only when sound
has to be skipped. After a hole the surviving fragments start seconds past the
device, so the panel read "a/v 2.5 s" for the rest of the film. Correcting the
content base keeps the panel honest and moves nothing else:

    if (FAudio_Starve_Num > 0) and
       (t - (FAudio_Base_PTS + FAudioTrans.Media_Seconds) > 1.50) then
      FAudio_Base_PTS := t - FAudioTrans.Media_Seconds;

The starve condition is not decoration: a device that runs 3 % slow (the Null
backend) accumulates pre-buffer continuously, and an unconditional half-second
threshold re-based every 17 s - relabelling real drift as sync. With the
starve condition, a 158 s run produces zero re-bases and a forced 3 s hole
produces exactly one, from 6.573 s to 8.941 s, after which the picture and the
clock advance together.

Two smaller guards came out of the same investigation: the clock may not run
more than 2 s past the newest queued picture (pulled back and logged), and the
audio start is held while the first fragment is more than 0.5 s in the future.

## Close with nothing loaded, and an unreadable media file

Two waits that a user feels but never sees in a log:

* DoFormClose waited up to 2 s for FWorker_Done even when no worker had ever
  been started (no file chosen). Guarded by FWorker_Started, close stays at
  0.5 s.
* -auto:<sec> with a media file that cannot be resolved sat behind an empty
  window for the whole run time. It now re-checks the source twice a second and
  closes after 3 s with "auto run: no media file to play, closing".

## Enlarging the window: resize through the window manager

Setting Form.Width/Height on this FMX build re-created the surface: the picture
restarted at 0 s and the frame stayed at its old size while the layout numbers
had already grown. The self test now posts WM_SYSCOMMAND/SC_MAXIMIZE, the same
path the maximise button takes, and the layout audit line proves the
follow-through:

    layout: client 1920x1008 video 1630x782 info 290x782 memo 1920x152 status 1920x28

## A freeze that leaves no trace, and how to make one

A report of "the picture freezes but the sound plays on" is not reproducible
from the run log alone, because the run log is written by the same thread that
draws: when the window thread blocks, the log stops at the same instant and the
file says nothing about why.

Three heartbeats, each written by a thread that does not depend on the others:

    ui_age    ms since the 16 ms window timer last ticked   -> thread blocked
    paint_age ms since the picture handler last ran         -> frames not drawn
    worker_age ms since the playback loop last advanced     -> decode stalled

A fourth, taken inside the library (Update calls and swaps), separates "no new
frame" from "new frame, never drawn". The judgement order matters; a blocked
window thread makes every other age look bad too:

    ui_age > 1500                     -> STALL[ui]
    worker alive, shown_age > 2500    -> STALL[picture]
    worker alive, shown fresh,
      paint_age > 2500                -> STALL[paint]  (drawing, not playback)
    worker_age > 3000                 -> STALL[worker]

Two numbers were added after the first field report:

    ui_stage    where the window thread last was. 1..6 the timer, 20..25 the
                picture paint. A stalled run with ui_stage=5 names the status
                flush; 23 names the raster lock. No guessing.
    paint_cost  duration of one paint from the performance counter. A 720p
                window measures 0..6 ms here; hundreds mean drawing.

## Logging must not be in the playback path

Measured on the machine this was written on: a mapped share answered in 14 ms
for one megabyte, and then, ten minutes later, did not answer for over a minute
(ping 1063 ms, Start-Process blocked for 60 s). Everything that writes to a
share synchronously inherits that pause. The run log used to be saved from the
producing thread - the window thread for the per second status line, the worker
for library messages - so a sleeping share froze both while the device thread
kept playing what it already held: the reported symptom, produced by logging.

The log is now a memory queue drained by a writer thread every 200 ms, which
keeps its batch and retries after 500 ms if the share is away. Playback never
waits for a disk. The close path asks the writer to stop, waits at most 700 ms,
and writes whatever is left on its own thread, because the process leaves a few
milliseconds after the window closes and would otherwise lose the close trace.
The closing screenshot is encoded on its own thread with an 800 ms bound for the
same reason.

## Swap the presented picture under a lock

    LockObject(raster);
    try raster.SwapInstance(fragment^.Data.VideoData); finally UnLockObject(raster); end;

SwapInstance is a plain pointer exchange with no lock of its own, while the
window thread draws the same raster. Without the lock the painter can read the
new bits with the old width and height; the visible result is a wrong or
endlessly long scaling pass - a still picture with the sound playing. The lock
covers the exchange only, never a decode.

## A missed invalidation heals itself

If frames keep arriving but the window has not painted for three seconds, the
watchdog sets a flag; the timer answers it with a direct Repaint, which does not
depend on the invalidation ever arriving. Tested with -dropinvalidate:12, which
suppresses Invalidate on purpose:

    STALL[paint] frames are presented but the window has not repainted for 2984 ms
      ui_age=0 paint_age=2984 worker_age=0 shown_age=31 ui_stage=5 paint_cost=4
    nudge: the window had not painted for 4000 ms, forcing a repaint

One nudge with normal lines afterwards is a healed invalidation; a nudge every
few seconds means the paint path itself is unwell.
