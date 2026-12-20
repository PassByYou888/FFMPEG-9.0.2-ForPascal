# Z.FFMPEG.Player1.pas - analysis, defect list, sync design (old unit 1085 lines)

## Structure of the old unit
1. `TFFMPEG_Player_Extract_Tool` - demux one video + one audio stream, decode
   both, hand raw frames to `OnVideo` / `OnAudio`.
2. `TFFMPEG_Player_Video_Transform` - sws to BGRA at a fixed target size.
3. `TFFMPEG_Audio_Transform` - swr to float stereo 44100, fragments queued for
   a BASS push stream (`DO_BASS_STREAMPROC` pulls from the queue inside the
   audio thread).
4. `TFFMPEG_Player_Sync_Tool` - raster queue + audio fragment queue + the
   `Update(raster)` call that decides what to show.

## Why the picture and the sound drift apart (the user's complaint)
* **Two clocks, one reconciliation.** Video is released when
  `(GetTimeTick - TrackerSeedTime)` reaches the frame PTS; audio plays on the
  sound card clock at whatever rate BASS pulls. The only moment the two are
  compared is the first video frame: `SyncAudio_(curr + AudioDelay)` picks the
  audio fragment around `curr`, then never again. Every millisecond of sound
  card / timer drift accumulates for the rest of the file.
* **`TrackerSeedTime` starts too early.** It is set in `ProcessVideo`/`ProcessAudio`
  at the first *decoded* frame, not at the first *shown* frame. Decoding runs
  ahead of playback, so the video timeline is already behind the real one at
  the first `Update`, and the offset depends on which stream's packet happened
  to be read first (nondeterministic).
* **The audio start drops the wrong fragment.** `SyncAudio_` does
  `Audio_Frag_Order.Next` (the fragment that covers `curr`) and then
  `Clear` + `Play`, so playback starts at the *next* fragment: a systematic
  offset of one audio fragment (1024 samples at 44.1 kHz = 23 ms) before drift
  even begins.
* **No drift correction, no drop policy.** `Update` delivers at most one frame
  per call and never discards frames that are already late; after a decode
  hiccup the video walks behind forever.

## Other real defects in the old unit
1  `Sync_Tool.Create` dereferences `FAudioStream^.time_base` and
   `FVideoStream^.time_base` unconditionally - a video-only file crashes.
2  `avpicture_get_size/fill`, `numByte * sizeof(Cardinal)` over-allocation (removed APIs).
3  `Transform` uses `CodecContext^.Height` as source height instead of the
   frame's, and reads `FrameRGB^.Data[0]` ignoring linesize.
4  `swr_alloc_set_opts` + `av_get_default_channel_layout(channels)` - both gone
   in 9.0 (`ch_layout` replaced `channels`; the opts pair is `..._opts2`).
5  **`swr_convert` out_count is `FBuff.Size` (352800 bytes) instead of the
   sample capacity 44100**: it is asked to write 8x more samples than the
   buffer holds, i.e. a guaranteed heap overflow on the first audio frame.
6  `FlushFrame` multiplies the converted sample count by `4 * 2` blindly and
   writes that many bytes - same overflow, and wrong size for any other layout.
7  Audio fragments carry raw `AVFrame.PTS`; video the same; both are compared
   against wall-clock seconds after multiplying by a time base read once in the
   constructor, without the stream `start_time` offset.
8  `ReadFrameAndDecode` recurses on AVERROR_EAGAIN (once per packet), flushes
   and `continue`s on EOF (never ends), and delivers only one frame per packet
   (extra frames of an audio packet stay stuck in the decoder, then
   `send_packet` reports EAGAIN).
9  Stream contexts are borrowed from `AVStream.codec` (gone in 9.0) and closed
   with `avcodec_close`.
10 `Close` uses `av_free_packet` (removed), `av_free` on frames (leaks their
    buffers), does not free the codec contexts, does not reset `Ready` or the
    event handlers; `OpenURL` overwrites the pointers without closing.
11 `Seek` uses `second = 0` (float equality), `AVSEEK_FLAG_ANY` (may land on a
    non-keyframe) and flushes nothing; frames before the target are returned.
12 `VideoTotal/AudioTotal` dereference `FFormatCtx` with no nil check;
    `CurrentStream_Total_Frame` trusts `nb_frames`.
13 `RealTimeMode` stops audio and lets video show the newest raster - a live
    stream loses sound with no explanation in the code.
14 `ProcessAudio` silently exits in real-time mode without consuming frames,
    and the BASS callback returns fewer bytes than requested on underrun
    without any indication.

## Sync design of the new unit (one clock, audio is master)
* Every queued fragment stores **seconds**, not raw pts: `FrameTimeOf` =
  best_effort_timestamp (fallback pts) x stream time base, `AV_NOPTS_VALUE`
  ignored, minus `start_time`, so a stream that starts at 5 s still plays its
  content from 0.
* `AudioClock`: BASS plays a continuous float stream, so
  `master = AudioBasePTS + BASS_ChannelGetPosition(stream, BASS_POS_BYTE) / (44100*2*4)`.
  `AudioBasePTS` is the time of the first sample actually queued, which makes
  the audio itself the master clock; the picture follows the sound card.
* Playback start (first `Update` that has a video frame):
  drop audio fragments older than `VideoBasePTS + AudioDelay - tolerance`, set
  `AudioBasePTS` to the first kept fragment, queue it and `Play`. Nothing is
  skipped after this point, so no systematic one-fragment offset.
* No audio (no stream, no BASS, real-time mode): `master = VideoBasePTS +
  (GetTimeTick - StartWall) * 0.001`, and `StartWall` is taken at the first
  shown frame, not at decode time.
* Video delivery: discard frames whose time is more than `LateDrop` (0.20 s)
  behind the master while more than one frame is queued, then show the first
  frame whose time is `<= master + 0.005`. This is what actually removes the
  "walking behind" behaviour.
* Audio feeding: fragments are pushed while playing; if the decoder runs more
  than `MaxAudioLead` (2.0 s) ahead of the master the fragment is dropped (with
  a log line) instead of growing memory without bound.
* `FixedAudioSync(delay)` re-aligns the audio start by `delay` seconds
  (positive = sound starts later content, the same direction the old code
  applied through `SyncAudio_(curr + AudioDelay)`).
* `RealTimeMode` keeps the old contract - audio stopped, newest raster shown -
  but is documented as "live video only".

## Resource ownership in the new unit
Streams own nothing: `AVCodecContext` is allocated per stream from `codecpar`
and freed by the player; frames with `av_frame_alloc` / `av_frame_free`;
packets with `av_packet_alloc` / `av_packet_free`; BGRA with `av_image_alloc`
(9.0: pointer via `data[0]`).

## Test plan (ffmpeg_test/player1_test, headless)
1 extract: open, 320x240, video+audio selected, PSF 25 / 44100
2 decode: 50 video and >80 audio frames, timestamps monotonic and ~1.96 s at
   the end, packet counters plausible
3 seek 1.0: next video frame ~1.0 s, picture differs
4 EOF: dsError, repeated call immediate
5 close/reopen: no crash, counters reset, info functions safe
6 video transform: 160x120, copy == borrow fingerprint
7 audio transform: converted byte size == nb_samples * 2 * 4 * (44100/src_rate
   ratio) within one frame; buffer sentinel after the write stays intact
   (proves the old 8x overflow is gone)
8 sync (no sound card): queue 50 frames, call Update every 10 ms; all frames
   shown, elapsed >= 1.8 s (pacing works, not a burst), and no frame shown
   twice (count == queue length)
9 sync late drop: push 3 frames with old times, Update must skip to the newest
   rather than replay them one per call
## Result (test passed)
`player1_test`: 44 checks, `failures=0`, exit 0. Log:
`ffmpeg_test/player1_test/reports/player1_test.log`.

Measured (sample.mp4, 320x240 25 fps + aac 44100 stereo, BASS present):
* decode: 50 video / 88 audio frames, first video 0.000 s, last 1.960 s,
  monotonic; audio time reached 2.0 s.
* audio conversion: byte count == nb_samples * 8 on every measured frame; 40
  conversions left a 64 KB canary untouched (the old out_count bug wrote 8x
  past the buffer).
* seek 1.0 s: next video frame at 1.000 s.
* EOF: reading terminates, later calls dsError immediately.
* close/reopen: 4 cycles each delivered a frame with counters restarted; info
  functions return 0 without touching freed objects.
* transform: copy and borrow are identical at 160x120.
* pacing with BASS active: 50 queued frames shown over 2.19 s (clip is 2.0 s),
  i.e. the video clock followed the sound card rather than dumping the queue.
* mid-playback stall: 700 ms without Update, then Update -> frames older than
  200 ms were dropped instead of replayed (Dropped_Video_Frames > 0).

Open question kept on purpose: with a 20 ms Sleep(10)-loop the last few frames
can overshoot the clip end; the caller is expected to poll at or below the
frame interval, which is the historical contract of Update().

## UI proof (2026-11-27)
* `ffmpeg_test/ui_player` is an LCL form created in code: TImage, status label,
  20 ms timer. It loads sample.mp4, feeds Player1's OnVideo/OnAudio into the
  sync tool, draws the raster returned by `Update`, and at 2.6 s captures the
  form with `GetFormImage`, writes `reports/ui_player.png` + `ui_player.log`,
  then terminates without user input.
* Run result: 44-50 shown frames (latest run 50), no exception, screenshot YAVG 88.7 (not black).
  `run_ui_test.ps1` performs the same run and fails if the capture is black.
* The GUI project is separate from the headless suite; it needs a desktop
  session and bass64.dll next to the executable.

