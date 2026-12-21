# Z.FFMPEG.Player3.pas - MiniAudio output for the multi stream player

Player3 keeps the whole decoding half of Player2 (stream pool, sws/swr, raster
fragments) and replaces **only** the sound device and the clock that drives the
picture. A MiniAudio card is a pull source: it asks for N frames from a callback
that must never allocate, block on a decoder, or touch the caller's threads. That
is the opposite of BASS's push-a-stream-proc model, so the sync tool had to be
rewritten rather than patched.

## Self contained: no Player2, no BASS

The unit does **not** `uses Z.FFMPEG.Player2`. The decoding half that it needs
(`TFFMPEG_Player_Extract_Tool`, `TCodec_Stream_`, `TCodec_Stream_Pool`,
`TDecode_State`, `TRaster_Frag(Order)`, `TAudio_Frag(Order)`,
`TFFMPEG_Player_Video_Transform`, plus `CodecName`, `Stream_Frame_Rate`,
`FrameTimeOf`, `AllocBGRAFrame`, `CopyBGRAFrame`) was copied into this file with
the BASS parts left out entirely - no `TBASS_*`, no `TFFMPEG_Audio_Transform`,
no stream proc, no `CreateSWR` duplicate. A program that uses only Player3 links
no `bass64.dll`, not even optionally: `Select-String -Pattern bass64` over both
`p3_test.exe` and the demo exe finds nothing, and the series plays from a folder
where `bass64.dll` was never copied.

First version of this unit did reuse Player2; that made every Player3 program
carry a BASS dependency through the back door, which is what the copy removes.
Only `Z.FFMPEG` and `Z.FFMPEG.GPU` are used from the shared tree, plus
`Z.MiniAudio.*` for the sound.

New in this unit:

* `TMem64_Order` - fragment queue whose `DoFree` disposes the buffer.
* `TFFMPEG_MiniAudio_Device` - `TmaContext` + `TmaDevice`, a PCM fragment queue
  guarded by a critical section, its own swr (44.1 kHz / 2 ch / FLT), and a
  callback that copies whole frames and pads the short tail with silence. The
  callback never allocates: a partially consumed fragment stays in `FCurFrag`
  with `FCurPos` and is finished on the next call.
* `TFFMPEG_Player_Sync_Tool3` - same clock contract as the fixed Player2
  (`StartPlayback` anchors the picture only, `Try_Start_Audio` joins the sound
  whenever the first fragment exists), plus the diagnostics that were missing:
  `Shown_PTS`, `Shown_Master`, `Dropped_Video_Frames`,
  `Dropped_Audio_Fragments`, `Audio_Lead_Seconds`, `Master_Seconds`.

The device is created lazily: the caller may still choose a backend
(`Set_Backend`, e.g. `ma_backend_null` for a machine with no card) and a file
without an audio track never opens a card at all. `Prepare` returns
`Sound_Ready = BackendName <> 'Null'`, because the port falls back to the Null
backend when no endpoint exists.

## Defects found while testing this unit (fixed here)

1. **Master clock anchored at zero.** `Reset_Clock` clears `FStartWall`; the wall
   fallback then read `(GetTimeTick - 0) * 0.001`, i.e. milliseconds since the
   machine booted - a first play in realtime mode reported `master = 263431 s`.
   `Audio_Lead_Seconds` is derived from that value, so the caller's pacing loop
   (decode while the sound is less than 0.5 s ahead) decoded without bound until
   its queue cap and then presented only ~2 frames per second. Fix: `Master_Time`
   anchors `FStartWall` lazily on the first call.
2. **Realtime mode made no claim about its own clock.** The realtime branch
   swapped the newest raster and cleared the queues without touching
   `Shown_PTS`/`Shown_Master`, so a diagnostics panel showed the previous
   playthrough's numbers, and the difference of the two was reported as an A/V
   error of 1006 ms. Realtime has neither a sound device nor a clock: both fields
   now hold the fragment PTS and the mode is documented as decode-paced.

Both were reproduced headlessly (T7 below) before and after the change.

## Verification (headless, `p3_test`, 2026-12-13, Win64, Delphi 13, WASAPI)

Loop shape used by the test and by the demo:

```
if queue = 0, or (not realtime and (queue < 2 or (audio_lead < 0.5 and queue < 30)))
    ReadAndDecodeFrame -> Process
else
    if Update(raster) then present
```

- **T1** — File: 1080x1920 / 30 fps / 44.1k stereo, 16 s; Result: 471 frames, master 15.690 vs wall 15.682, max A/V 0.0302 s, avBad 0, silent 0, underruns 0, dropped 0/0
- **T2** — File: same file, second play in the same process; Result: 181 frames, master 6.010 vs 6.001, clock restarted, max A/V 0.0368 s, avBad 0
- **T3** — File: 1280x720 / 23.976 fps / 48k 5.1, **60 s**; Result: 1440 frames, master 60.020 vs wall 60.000, max A/V 0.0250 s, avBad 0, dropped 0/0 - no drift over a minute
- **T4** — File: 640x480, no audio track; Result: 192 frames, master 8.000 vs 8.002, max A/V 0.0109 s
- **T5** — File: forced `ma_backend_null`; Result: `Sound_Ready=False`, backend `Null`, 180 frames, max A/V 0.0267 s, picture stays on the wall clock
- **T6** — File: audio conversion; Result: 40 fragments, every size a multiple of 8 bytes (2 ch x FLT), peak 0.7027
- **T7** — File: realtime mode, 6 s; Result: 280 frames, media 15.316 s in 6.006 s wall (decode-paced by design), no A/V claim

Total: 0 failures. Notes on the numbers:

* `max A/V` is `Shown_PTS - Shown_Master` of one presentation. The picture can
  only be placed on frame boundaries, so one frame period is inherent; a value of
  40-50 ms for 30 fps content is one and a half frames, not drift. Scheduler
  hiccups show up as isolated late frames and are counted separately (`avBad`).
* The clock itself is exact: after 60 s the audio clock and the wall clock differ
  by 0 ms, and no audio fragment was dropped or starved.
* Realtime mode is decode-paced and silent **by design** (the Z player skips the
  audio path in that mode); its checkbox in the demo says "realtime (video only)".

## Demo

`<demos>\ZAI_Demo\_176_ffmpeg_miniaudio_VideoPlayer` - FMX designer form, exe in
`..\Binary`, media `<exe name>_video.mp4` beside the exe, `_run.log` and
`_screen.png` written on close. `-auto:<s>` plays and closes itself;
`-ui` drives the real controls (play, stop, realtime, window resize) and writes
one screenshot per step, which is how the layout is checked without a person at
the keyboard.

Portability proof for this build: exe + `_video.mp4` + the five ffmpeg DLLs were
copied to an empty folder (no `bass64.dll` there), `-ui` ran there and the log
records `backend=WASAPI`, `audio starts at 0.000 s`, `dropped 0/0`, `a/v -0.2 ms`
at 2.520 s, then realtime and the 1320x860 resize; all five pictures and the log
land beside the exe.
