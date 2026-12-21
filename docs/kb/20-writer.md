# Z.FFMPEG.Writer.pas - port notes

Old source: `<core-lib>\ffmpeg\Z.FFMPEG.Writer.pas`, 512 lines.
New source: `<core-lib>\ffmpeg_new\Z.FFMPEG.Writer.pas`.
Test: `ffmpeg_test\writer_test` (lazbuild project, log in `reports\writer_test.log`).

Status: **passing** - `writer_test failures=0`, exit code 0. Both produced streams
were decoded back with the shipped `ffmpeg.exe` (`-f h264`, `-f mjpeg`, exit 0,
no error output).

## What the unit does

`TFFMPEG_Writer` wraps a video encoder: open a codec (by id, by name, or the
`OpenH264Codec` / `OpenJPEGCodec` conveniences), convert every `TMRaster`
(BGRA, whatever its size) to the encoder's pixel format through sws_scale,
submit the frame, and append the packets the encoder returns to a caller
supplied `TCore_Stream`. `Fast_Encode_As_MJPEG` is a one-shot helper used for
thumbnails.

Public surface is unchanged from the 4.0 unit, because the Reader's
`ExtractVideoAsH264` and the `zAI` wrappers call it.

## Defects fixed while porting

- **1** — defect: `av_codec_next()` removed in 5.0, `PrintEncodec` would call a nil pointer; fix: `av_codec_iterate(@opaque)` loop
- **2** — defect: `sws_scale()` wrote into `Frame` *before* `av_frame_make_writable()` - when the encoder still held a reference this modified memory it was reading; fix: make_writable is called first
- **3** — defect: scaler created once for the open-time size; any other raster size was silently resized with `TMRaster.Zoom()`, i.e. the caller's raster was mutated, and quality was lost twice; fix: `sws_getCachedContext()` rebuilt on demand, caller's raster untouched
- **4** — defect: context/frame used `Width - (Width mod 2)` while `FLastWidth/Height` and the scaler used the raw values, so odd input produced a stride mismatch; fix: one rounded value is used everywhere and reported by LastWidth/Height
- **5** — defect: pixel format taken blindly; in 9.0 `AVCodec.pix_fmts` no longer exists, open failed with a cryptic error; fix: `avcodec_get_supported_config(AV_CODEC_CONFIG_PIX_FORMAT)` chooses a supported format (preferring YUV420P) and logs the substitution
- **6** — defect: options travelled to `avcodec_open2()` through an `AVDictionary` that was never freed; a typo produced only "Invalid argument"; fix: `av_opt_set(ctx, key, value, AV_OPT_SEARCH_CHILDREN)`, per-option rejection logged
- **7** — defect: `Fast_Encode_As_MJPEG()` returned True unconditionally; fix: every step is checked, failure returns False
- **8** — defect: failed open left a half-initialised object (context allocated, frames maybe not); fix: every failure path calls CloseCodec; `VideoCodec` (a borrowed pointer) survives it
- **9** — defect: `Flush()` ignored `avcodec_send_frame(nil)` errors and left packets unwritten on the error branch; fix: errors logged with `av_err2str`, packets always drained

Two ordering bugs were found by the test itself, not by reading:

* `CloseCodec()` originally cleared `VideoCodec`, and `InternalOpenCodec_`
  stored the codec *before* calling it, so `avcodec_open2` received nil. The
  codec pointer is now assigned after the cleanup and CloseCodec leaves it
  alone (it is borrowed from the library).
* `FAddional_Options.ProgressM(OptionToDict)` crashed with an access violation
  deep inside the dictionary build, and the *only* symptom surfaced later as
  "Access violation" from `av_dict_count`. Instrumented DIAG output proved
  `AV_Options^` read back as `2` even though the pointer printed correctly, i.e.
  a pointer-to-pointer dereference problem in this FPC build. Switching to
  `av_opt_set` removed the pattern entirely instead of hiding it.
  `THashStringList.ProgressM` itself is fine: `writer_test` check
  "ProgressM delivers every pair" passes with 2 of 2 pairs, so the callback
  plumbing of the base library is not at fault.

## Base library / binding changes made because of this unit

* `Z.FFMPEG.Const.inc`: `AVERROR_EAGAIN` added. FFmpeg 9.0 no longer publishes
  it in `error.h` (C code writes `AVERROR(EAGAIN)`), but every send/receive
  loop needs it. Value is defined per target (-35 on Darwin, -11 elsewhere) and
  was verified against the shipped DLL: the test opens an MJPEG encoder, calls
  `avcodec_receive_packet` with nothing submitted, and compares the returned
  `-11` with the constant.
* `Z.FFMPEG.pas`: added `PAVPixelFormat = ^TAVPixelFormat`. It was missing while
  `PAVSampleFormat` existed, which broke `avcodec_get_supported_config` callers.

## Behaviour notes for callers

* `PixelFormat` is the requested format before an open and the effective format
  after it.
* `LastWidth` / `LastHeight` are the encoder geometry (even numbers), not the
  caller's raster size.
* `FrameIndex` (new, additive) is the PTS of the next frame; it only advances
  when a frame really reached the encoder.
* `OpenCodec` no longer resets `PixelFormat` to YUV420P behind the caller's
  back; `OpenJPEGCodec` still forces YUVJ420P because MJPEG is full range.

## Test coverage (writer_test)

- **ProgressM delivers every pair** — option plumbing works
- **av_dict_set/get/count/free** — binding dictionary API is sound (2 entries)
- **AVERROR_EAGAIN == library** — constant correctness, measured, not assumed
- **MJPEG 40 frames, SOI marker, FrameIndex** — basic encode path
- **321x241 input -> 320x240, raster untouched** — odd size and no side effects
- **GRAY8 request -> substituted format** — pixel format negotiation
- **libx264 + `preset` + typo option** — options applied, typo logged, stream has Annex-B start code
- **Fast_Encode_As_MJPEG** — one-shot helper reports the truth

External validation: `ffmpeg.exe -v error -f h264 -i writer_h264.h264 -f null -`
and the same for `-f mjpeg` both exit 0 with no diagnostics.
