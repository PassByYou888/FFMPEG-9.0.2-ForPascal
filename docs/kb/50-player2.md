# Z.FFMPEG.Player2.pas - analysis, defect list, sync design (old unit 1270 lines)

## Difference from Player1
Player2 is the *multi stream* player: it decodes **every** video/audio stream in
the file into a pool, each with its own sws/swr resources, and the caller
chooses which stream feeds the picture and which the sound
(`Set_Codec_Stream`). Frames are handed to `Sync_Tool.Process(Codec_Stream_)`,
which stores rasters and audio fragments; `Update(raster)` aligns them.

Public surface (must survive): `TCodec_Stream_` record with all fields,
`TCodec_Stream_Pool`, `TFFMPEG_Player_Video_Transform(Trigger, Width, Height,
Ready, Create, Transform(Input: PCodec_Stream_, ...))`,
`TFFMPEG_Audio_Transform(Trigger, Ready, Buff, TransformTo(Input), FlushFrame
(Input), Flush x2, Clear, Prepare, Play, Stop, isStop/isPrepare/isPlaying/
isWaiting)`, the raster/audio fragment types, `TFFMPEG_Player_Sync_Tool`
(AudioDelay, SyncAccuracy, VideoTrans, AudioTrans, RealTimeMode, Calibration,
Calibration_*, Video/Audio_Codec_Stream, Serialized/Auto_Write_Serialized,
Process, Set_Codec_Stream, Sync x2, Update, counters), and
`TFFMPEG_Player_Extract_Tool` with `Create x2`, `OpenURL(URL, RTSP_Used_TCP)`,
`ReadAndDecodeFrame`, `Close`, `Get_VideoStream_Fit`, info functions, events
`OnVideo/OnAudio(Codec_Stream_)`.

## Sync defects (the same class of problem as Player1)
1  Calibration is a *one shot*: `FCalibration` compares the two queue heads,
   shows one video frame, flushes **one** audio fragment, plays, and from then
   on the video is timed by `GetTimeTick` while the sound runs on the sound
   card. Any drift after that instant is never corrected.
2  In the calibrated branch `at` is computed and never used; every `Update`
   flushes **the entire** audio queue, so audio is played as fast as decoding
   produces it. The sound card buffer grows without bound and the queue drains
   long before the picture reaches those frames: guaranteed desync on any
   stream longer than a few seconds.
3  If either queue is empty the calibration loop does not run at all: with
   video frames queued and no audio fragment, `Update` returns False forever -
   the picture freezes waiting for sound.
4  `Update` for audio-only returns False even after starting playback, so a
   caller that loops `while Update` treats "playing" as "finished".
5  RealTimeMode clears the audio queue on entry, so a live stream loses sound;
   it also shows the newest raster and clears the video queue (intended drop,
   but the audio side is not documented).
6  `FCalibration` is never invalidated when a stream is switched or the player
   is reopened; the old calibration PTS remain and comparisons are meaningless.
7  Raw `AVFrame.PTS` x `TB` everywhere (no best_effort_timestamp, no start_time
   offset, PTS <= 0 dropped from the time counters).
8  `Set_Codec_Stream` for an audio switch clears `Raster_Frag_Order` - it throws
   away the video queue of the *other* stream.
9  `Process` with Auto_Write_Serialized serializes and **recycles the memory of
   the raster it just queued**: the fragment that Update later swaps into the
   caller is empty.

## Other defects
10 `BuildCodec` uses `FFormatCtx^.streams` / `av_st^^.Codec` (gone), borrows the
   stream context, opens the decoder into it.
11 `TCodec_Stream_.Free` uses `avcodec_close`, `av_free` on frames (leaks), no
    context free at all.
12 `avpicture_get_size/fill` + `av_malloc(size * sizeof(Cardinal))`; `Transform`
    uses `CodecContext^.Height` and class `Width/Height`, so with two video
    streams the second overwrites the first's geometry (out of range reads).
13 `swr_alloc_set_opts` + `av_get_default_channel_layout(channels)` (gone);
    **out_count is `FBuff.Size` (bytes) instead of samples** - the same 8x
    overflow as Player1.
14 `ReadAndDecodeFrame` recurses on EAGAIN, flushes and continues on EOF (never
    ends), returns one frame per packet so extra frames stay in the decoder.
15 `Close` uses `av_free_packet`, does not free contexts, does not reset
    `Ready`; `OpenURL` does not close the previous file and leaks the option
    dictionary.
16 `VideoTotal/AudioTotal` dereference `FFormatCtx` without a nil check;
    frame counts trust `nb_frames`; audio PSF reads `r_frame_rate`.

## Design of the new unit
* Codec contexts owned per stream (alloc + parameters_to_context + free), one
  `AVFrame` per stream, packet owned by the player. Video output geometry kept
  per stream (`Out_Width/Out_Height` additive) so several video streams can be
  scaled independently; class `Width/Height` mirror the first configured one.
* Audio: one `SwrContext` per audio stream (created with `av_channel_layout_*`
  and `swr_alloc_set_opts2`), shared float-stereo buffer, out_count in samples.
* `ReadAndDecodeFrame`: poll every enabled decoder before reading a packet;
  EOF sends a nil packet to each decoder and drains; timestamps are seconds
  from the frame (best_effort_timestamp/px, minus start_time).
* Sync: audio is the master clock when it plays
  (`AudioBasePTS + BASS position / bytes-per-second`); wall clock anchored at
  the first *shown* frame otherwise. Playback start anchors the picture; the
  sound card joins through `Try_Start_Audio`, which drops fragments that are
  already behind the master and re-anchors the audio clock so it carries the
  same value the master had at the switch. Audio is fed forward while playing;
  `C_Max_Audio_Lead` (10 s) is only a memory guard.
* `FSyncAccuracy` is used as the start-alignment window and as an extra drop
  tolerance; frames more than `max(0.2, accuracy)` behind the master are dropped
  while something newer is queued.
* Stream switching (`Set_Codec_Stream`, video or audio) resets the clock
  (`FCalibration`-equivalent state) but never clears the other queue. The old
  `Calibration*` fields remain as public/protected members for source
  compatibility; they now describe the current anchor.
* Audio-only: Update feeds the sound card and keeps returning False, because it
  still delivers no raster (documented contract).
* Auto_Write_Serialized serializes a **copy** of the frame, so the queued raster
  keeps its pixels.

## Test plan (ffmpeg_test/player2_test, headless)
1 open: pool has 2 streams, video/audio selected, 320x240, PSF 25 / 44100
2 decode: 50 video + >80 audio frames, monotonic seconds, last ~1.96
3 sync pacing: queue the whole file, Update every 10 ms -> 50 shown in ~2 s
4 mid-playback stall -> dropped frames > 0
5 audio conversion: bytes == samples * 8, canary survives 40 conversions
6 video transform: 160x120, copy == borrow, per-stream Out_Width/Height
7 serialized regression: Auto_Write_Serialized on -> queued raster still has
   pixels when Update returns it
8 close/reopen: ready false, info functions safe, counters reset
9 EOF: dsError and immediate repeat

## Closing pass (2026-11-27)
* Decoding is gated to the selected streams (`Is_Selected_Stream`). Before
  this, every audio track was polled and published, so on a file with two
  audio tracks `Current_Audio` alternated between them and the sound card got
  interleaved programmes. Selected-only decoding also keeps packet counters
  meaningful (they now count packets that actually reached a decoder).
* Switching audio mid-playback is tested with `media/sample2a.mp4` (h264 +
  stereo 440 Hz + mono 880 Hz). The switch clears the audio queue only, the
  video queue survives, the second track produces frames, the abandoned track
  stays silent, and `Current_Audio` remains on the new track.
* player2_test is now 72 checks, failures=0. Video switching is tested too:
  sample2v.mp4 has 320x240 and 160x120 tracks with a 10-frame GOP, the switch
  clears only the video queue, the second track decodes, and the queued raster
  is 160x120.


## Fix pass (2026-12-13): "first play has no sound"

Reported on `_112_ffmpeg_and_bass_VideoPlayer`: the first playback of a file
showed the picture but stayed silent, a second play was not reliable either.

Root cause, reproduced headless (`<temp>`\p112\repro): the first `Update` call
routinely arrives before a single audio fragment has been decoded, because the
demuxer hands out the leading video packets first. The old `StartPlayback`
committed the anchor anyway, ran its skip loop over an empty queue, then hit
`if Audio_Frag_Order.Num <= 0 then exit` - with `FCalibration` already True and
`FAlignReady` still False. Nothing ever retried, so the audio queue grew for the
whole file and the card was never started. Log evidence before the fix:
`FIRST UPDATE with video: vq=1 aq=0 ... playing=False`, and after 4 s:
`shown=115 aq=84 pos=0.000`.

Second defect found in the same pass: `C_Max_Audio_Lead` was 2 s and any audio
fragment further ahead than that was thrown away. A caller that keeps a 50-frame
video queue (as `_112` does) reads ~2.1 s ahead at 23.976 fps, so *every* audio
packet of such a file was dropped and the card went silent for good after the
first underrun. Reproduced with `1_10.mp4` (720p, 23.976 fps, 48 kHz 5.1):
`pos` froze at 4.4 s, `droppedA` climbed to 650, playback continued silent.

Changes:
* `StartPlayback` now only anchors the picture. `Try_Start_Audio(Now_)` starts
  the card at the current master: it drops fragments older than
  `Now_ + AudioDelay - 0.04`, anchors `FAudioBasePTS` so the master does not
  jump, and restarts the BASS stream at position 0 (`Play(True)`) because a
  stopped channel keeps its old position.
* `Update` retries `Try_Start_Audio` on every call until it succeeds, then
  re-reads the master. This also survives a device that is not ready yet.
* A failed start is retried at most every 100 ms and logged once, so a machine
  with no usable output does not call BASS 60 times a second.
* The audio queue is bounded at 1024 fragments while the card is not running,
  so "no device" cannot turn into a leak.
* `C_Max_Audio_Lead` is 10 s and documented as a memory guard; ahead of the
  master is future sound, not stale sound.
* A card that stops consuming while it has data is re-armed at the current
  master after `C_Audio_Restart_Ms` (750 ms), so a device hiccup costs a gap
  instead of the rest of the clip.
* New public helpers: `Try_Start_Audio`, `Audio_Lead_Seconds`, `Master_Seconds`.

Verification (headless, `repro2`, decode loop of `_112`, 16 s per file):

- **young_girl_and_song.mp4** — fps: 30; audio: 44.1k stereo; result: audio starts at 0.000 s, pos 15.774 / master 15.774, drops 0
- **market2.mp4** — fps: 30; audio: 44.1k mono; result: audio starts, pos 15.727, drops 0
- **1_10.mp4** — fps: 23.976; audio: 48k 5.1; result: audio starts, pos 15.777, drops 0 (was silent after 4.4 s)
- **gameOfThrones.mp4** — fps: 23.976; audio: none; result: wall clock, master 16.000 at wall 16.002

The master clock runs 1:1 with the wall clock in every run; the only offset is
the 0.22 s one-time device start latency before the first sample is consumed.
`_112` was rebuilt and run with `-auto:6`: the run log contains
`audio starts at 0.000 s (master 0.016 s, offset -0.016 s)` and
`play done: dropped video=0 audio=0`, and the demo screenshot shows the frame.