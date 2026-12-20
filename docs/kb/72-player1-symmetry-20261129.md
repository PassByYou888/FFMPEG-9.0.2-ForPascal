# 72 — Player1 timeline symmetry, VideoTotal fallback, silent probe (2026-11-29)

Continuation of kb/71. The two asymmetries left open there are closed, and the
startup log noise that polluted test reports is gone.

## 1. Player1 had the same raw-stream defect as Player2, unfixed and untested

`player1_test` only ever played an mp4, so nothing exercised a stream without
timestamps. A harness (`app_test\app_player1`) was written first and used to
prove the failure before touching the unit.

Measured before the fix, `raw_h264.264` (50 frames, 25 fps, 2 s content):

```
geometry 320x240, frame rate 50.000, duration 0.000 s, total frames 0
video 50, audio 0, updates 50, last pts 0.000, wall 782 ms
```

Three separate symptoms from one root cause:

* `FrameTimeOf` answers -1 because a raw elementary stream carries no PTS;
* `Publish_Video` only assigned the time `if t >= 0`, so `Current_VideoStream_Time`
  stayed at 0. Every frame therefore reached the sync tool stamped 0.0;
* `r_frame_rate` for raw content is the *field* rate, so 25 fps content reports
  50. The sync tool then believed a 2 s clip lasted 1 s.

A player that decodes everything but stamps it all at zero looks like
"it plays, but instantly and without progress" — exactly the class of defect
that is easy to declare fixed by accident.

### The fix

1. `CurrentVideoStream_PerSecond_Frame` now applies the same rule as
   `Z.FFMPEG.Reader` and Player2: when the stream has no duration and no frame
   count (containerless), and `avg_frame_rate * 1.5 < r_frame_rate`, the
   measured rate wins. 50 -> 25 for the test clips.
2. New private `VideoFrameTime(F_)`: returns the container timestamp when it
   exists, otherwise `Current_Video_Frame / psf`. Both call sites
   (`Publish_Video`, and the non-event branch of `Receive_Video`) go through it;
   the old code computed the time twice in one branch and could drift.
   `Publish_Video` now always assigns, which is what stops the stale zero.

After the fix, same file: `frame rate 25.000`, `last pts 2.000`, `wall 1985 ms`.
`raw_h265.265` identical. The mp4 cases are unchanged (last pts 1.960,
wall ~2140 ms), which is the control that proves nothing regressed.

### Assertions that would have caught it earlier

`app_player1` no longer trusts "N frames decoded". It also requires:

* the last presentation time to match `frames / psf` within 0.15 s;
* the wall clock to be at least 70 % of the content duration.

Both are derived from the player's own reported rate, so a wrong rate cannot
hide: with the old 50 fps, "content" computes as 1.0 s and the timestamp check
fails first.

## 2. VideoTotal: stream-level fallback, no recursion

`VideoTotal` returned 0 whenever the *format* duration was unset, even when the
video *stream* knew its duration. Both players now fall back to
`stream.duration * time_base` — read directly, because
`CurrentVideoStream_Total_Frame` calls `VideoTotal` and the reverse would
recurse. Raw streams still answer 0; ffprobe reports `N/A` for them too, so the
honest contract is "0 means unknown, not empty". This is documented in the
comment so a future progress bar does not treat it as a length.

## 3. The startup probe no longer writes into the load log

`Z.FFMPEG.pas` runs `Load_ffmpeg()` at initialization so a demo that drops the
DLLs beside its executable needs no call of its own. That probe failed in any
program that loads from a directory later, and because the log was never
cleared, `apitest` printed:

```
[INFO]   failed avutil-61.dll (os error 126)
... seven lines ...
checks=418 failures=0
```

Misleading: the library loaded fine two lines later. Two changes:

* `Load_ffmpeg` clears `FFmpeg_Load_Log` at entry — the log describes exactly
  the current attempt;
* `FFmpeg_Quiet_Load` suppresses log writes for the implicit probe only.

`apitest`'s report is now clean (`### apitest build=0` / `checks=418
failures=0`), and an explicit load still logs every library it touches.

## 4. Verification

* `ffmpeg_test\tools\build_all_tests.ps1` after all three changes:
  `ALL DONE failures=0` (8 projects, apitest 418 checks).
* `app_test\tools\run_all.ps1`: includes the new `app_player1` cases and raw
  `.264/.265` for Player2 as well.
* Delphi harnesses rebuilt, unchanged behaviour (the changes are in shared
  units, so they were re-run rather than assumed).
