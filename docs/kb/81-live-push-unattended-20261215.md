# 81 - Unattended live push: surviving outages, server restarts and a dead worker

Date: 2026-12-15
Scope: `X:\ffmpeg\Z.FFMPEG.Pusher.pas`, `Q:\FFMPEG_Demo\_905_LivePushLab`,
`Q:\FFMPEG_Demo\_906_LivePullLab`, `S:\ZAI_Demo\_179_ffmpeg_pusher_LivePush`.

The question this round answers: a publisher left alone for hours, with nobody
watching the screen, has to keep publishing through a link that drops, a server
that restarts, a worker that dies, and its own process dying. Nothing here is
policy-on-paper; every claim below carries the log line or the number that
proved it.

## 1. The library defect: the PTS jumped by the length of the outage

`Push_Raster` derives the timestamp of a frame from the wall clock:

```
expected := ((now_us - FStart_US) * FFPS + 500000) div 1000000
```

While the link is down the clock keeps running but no frame is written, so the
first frame after a reconnect was assigned a PTS *ahead* by the whole outage:

| outage | PTS jump before the fix |
| ------ | ----------------------- |
| 22.6 s | 22.6 s |
| 35.7 s | 35.7 s |

A player or a segmenter sees that as a discontinuity, and a slice-based packager
cannot cut a segment across it - the stream looks "stuck" from the viewer side
even though bytes are flowing again.

Fix, in `Try_Reconnect` right after a successful `Open_Container`:

```pascal
FStart_US := now_us - Int64(FNext_Video_PTS) * 1000000 div FFPS;
```

The origin of the timeline is moved forward by exactly the outage, so the next
frame continues where the last one stopped. The amount removed is reported:

```
Z.FFMPEG.Pusher: timeline rebased, 35661 ms of outage removed from the PTS
```

Measured consequence: a 75 s run with one 35.7 s outage ends with
`live 39.3 s` - media time, not wall time. That is the intended meaning now, and
the demo logs both.

## 2. The status queue does not drain itself - this leaked in every long run

`Z.Status.DoStatus` only *queues*; the queue is drained by `CheckDoStatus`, which
runs when the main thread pumps (`Z.Core.OnCheckThreadSynchronize` hook). A demo
that never pumps therefore:

* never shows a single library message (the log stayed silent about link loss,
  reconnects and the rebase - measured: 150 s soak, zero `lib:` lines), and
* grows `Text_Queue_Data_Pool__` for the whole run.

Every embedding application now calls `CheckDoStatus` from its UI timer:

| demo | line |
| ---- | ---- |
| `_905` | first statement of `tmrUiTimer` |
| `_906` | first statement of `tmrUiTimer` |
| `_179` | already pumped through `CheckThread` in `fpsTimerTimer` |

After the fix the same soak shows the library talking:

```
lib: [8736] Z.FFMPEG.Pusher: link lost: av_interleaved_write_frame(stream 1) (error -10054)
lib: [8736] Z.FFMPEG.Pusher: reconnect failed, next attempt in 1000 ms
lib: [8736] Z.FFMPEG.Pusher: timeline rebased, 35661 ms of outage removed from the PTS
lib: [8736] Z.FFMPEG.Pusher: reconnected (#1)
```

## 3. Supervisor: two defects found by measuring, not by reading

The supervisor watches a published snapshot and restarts the worker. Two things
were wrong in the first implementation, both caught by a soak test intended to
prove the feature worked.

### 3.1 `-noreconnect` did nothing

`Start_Push` reads the check box back (`FReconnect := chkReconnect.Checked`), so
the command line value set at parse time was overwritten one call later. The
test that was supposed to exercise the supervisor actually exercised the
library's own reconnect: `connect 2, reconnect 1`. Fixed by clearing the box
itself when the switch is parsed.

### 3.2 "frames pushed" is not progress

`Push_Raster` keeps counting while the link is down. With the server killed and
reconnect off, the counter climbed to 1250 while `state` said `failed` - a
supervisor keyed on that counter concludes "healthy" and never acts.

Progress is now defined as `state = streaming` **and** the frame counter moving.
`reconnecting` is deliberately left alone: the library is already retrying with
its own backoff (500 ms → 8 s), and a restart there would reset that backoff on
every attempt. `failed`, `closed` and `idle` while a push is meant to be running
are what the supervisor acts on, after 10 s.

## 4. Measured behaviour

Hardware: AIBASE2, Windows, FPC 3.2.2 / Lazarus, Delphi 13 dcc64, mediamtx 1.0.0
(v1.0.0, RTMP 1935), FFmpeg 9.0.2.

### 4.1 Library reconnect path (`_905 -auto:150 -keepalive`, server killed at t=25 and t=80)

```
t=12  ws 136.5 MB
t=25  server killed      -> err 1, state reconnecting, backoff 1/2/4/8 s
t=45  server back        -> connect 2, timeline rebased 35661 ms, forcing IDR at pts 422
t=80  server killed      -> err 2
t=100 server back        -> connect 3, reconnect 2
t=140 ws 136.7 MB alive
exit 0, log 3911 bytes on disk
```

`forcing IDR at pts 422` is the proof that the timeline is continuous: frame 422
is the one that would have been sent next anyway, not one 35 s later.

### 4.2 Supervisor path (`_905 -auto:75 -keepalive -noreconnect`, server killed at t=14)

```
08:50:14  link lost (-10054), worker keeps looping with state failed, frames still climbing
08:50:36  watchdog: failed for 10000 ms, restarting the worker (#1)
08:50:36  supervisor restart #3: starting a new worker
08:50:45  server back
08:50:49  supervisor restart #5 -> opened, connected, forcing IDR at pts 0
08:50:53  heartbeat: streaming, pushed 110, dropped 0
08:51:18  worker finished: 29.4 s, frames 735/735 drop 0, write err 0
```

Restart attempts cost one 5 s connect timeout each (`error -138`, ETIMEDOUT,
cut by the pusher's own IO deadline), so with the backoff the retry period is
about 5-6 s: a server that comes back is picked up within one period.

### 4.3 Delphi side (`_179 -auto:45 -keepalive -noreconnect`)

```
08:56:55  server killed
08:57:05  supervisor: failed for 10000 ms, stopping the worker (stall restart #1)
08:57:05  worker finished: failed ..., 25.7 s, frames 391/641 drop 250, write err 1
08:57:15  server back
08:57:15  supervisor restart #3 -> streaming
08:57:23  auto: finished, 7.9 s, frames 197/197 drop 0
```

### 4.4 UI self test (`_179 -ui`, screenshots written by the program itself)

`ui_1_pushing.png` shows `state: streaming`, `frames: 85 pushed / 85 encoded`,
`dropped: 0`, library lines in the memo, font 12, no clipping.
`ui_3_resized.png` at 1382x914 shows the preview, the info panel and the log all
following the window through their anchors.

## 5. Log that survives the process

Both demos append one line at a time instead of rewriting the file:

* `_179` used to rewrite the whole `_run.log` on **every** line - quadratic in
  run length, and a rewrite cut short by a crash leaves a truncated log. Now
  `TFile.AppendAllText` per line; the in-memory copy is capped at 4000 lines so a
  week-long run cannot leak through its own log.
* `_905` appends on a 3 s timer from a locked list (`Flush_Log_To_File`).
* Both delete the previous log at startup, so a crash cannot be confused with
  the run before it.
* `_179` timestamps are wall clock (`hh:nn:ss.zzz`), not a tick count: an
  unattended log is read next to the server's log, and `294310.437` lines up
  with nothing.
* `_179` also writes its two header lines (`# _179 live push`, `# exe ...`)
  through the same append path, so they reach the file.

## 6. Known gap - stated, not hidden

If a worker is parked inside a call and never returns, the supervisor reports it
once (`worker still busy after the stop request, waiting for the IO deadline to
fire`) and does not force a second worker. Two threads over one frame raster
would trade a torn second for a data race, and the library's per-write and
per-connect IO deadline (6 s, `IO_Timeout_MS`) is what makes a parked worker
return in practice. Measured: no such case occurred in any run above; every
worker left its loop within one frame period.

The real backstop for "the process itself is gone" is a process-level watchdog
outside the app (Task Scheduler / systemd / a supervisor script), not code
inside it.

## 7. Command line, both demos

| switch | meaning |
| ------ | ------- |
| `-auto:<seconds>` | push for that long, write evidence files, exit |
| `-keepalive` | supervisor on: restart a dead worker, restart a stalled one |
| `-noreconnect` | `Auto_Reconnect := False`; the link error kills the worker and the supervisor is what brings it back |
| `-ui` (`_179` only) | scripted UI walk-through, screenshots written by the program |