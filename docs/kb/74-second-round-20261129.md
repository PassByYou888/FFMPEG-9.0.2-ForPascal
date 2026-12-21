# 74 - Second-round deep test: four real usage patterns, Win64 + Linux64

Round two of the FFmpeg field test. Round one (kb 70-73) proved the 9.0.2 binding
works; this round rebuilds the *usage styles* found in `<temp>` and `<demos>` as running
programs and starts extending the matrix past Win64.

## What the scan said (recap)

- `<temp>` 4838 Pascal files, 42 mention FFmpeg: `Z-AI1.41` 24, `ZR` 8, `ZRD` 10.
- `<demos>` 14 hits, byte-identical to `<temp>\Z-AI1.41\Demo` (`<demos>` is the demo library root,
  Z: the working copy).
- Three code lineages: `PasAI.FFMPEG.*`, `ZR.FFMPEG.*` (DLL major 57),
  `Z.FFMPEG.*` (the ported one, DLL major 61/63).
- Eight usage styles were extracted; four of them were previously untested and
  are covered by the new harnesses below.

## New harnesses (all in `<core-lib>\ffmpeg\app_test\`)

- **`app_demo_loopseek`** — replicates: `_16/_17/_27/_40_41/_42_43/_44_45/_46/_85`: `ReadFrame(raster, False)` in a timer, `Seek(0)` on False; what it proves: every pass decodes the whole clip, first/last frame hashes are identical across passes, presentation time is monotonic and spans the clip, raster geometry follows the reader
- **`app_tool_encode`** — replicates: `ZR\tools\MPEGEncodeTool`: 5-arg `Reader.Create`, `Addional_Options.ImportFromStrings`, `OpenH264Codec(named)` with CPU fallback, `EncodeRaster` loop, `Flush`; what it proves: named encoder (libx264/libx265/h264_nvenc) or CPU fallback is accepted, the written stream reopens, frame count/geometry/time survive and colour stays within tolerance 30
- **`app_remote_mjpeg`** — replicates: `ZRD\ZRemoteDesktop_Chinese\ZRemoteCodec_MJPEG.pas`: `OpenJPEGCodec` + `TFFMPEG_VideoStreamReader.WriteBuffer`; what it proves: the same byte stream fed whole and fed in 13/97-byte pieces yields the same frame count, geometry and colour, i.e. chunk boundaries inside a JPEG do not lose frames
- **`app_loader_modes`** — replicates: three loader styles in the collection: implicit unit initialization, `Load_ffmpeg(<dir>)` after an `FFMPEGOK` probe, and the no-argument `Load_ffmpeg()`; what it proves: each style ends with a working binding and a real decode afterwards

## Results

Win64 (Lazarus 4.x / FPC, `lazbuild`), 2026-11-29:

- `app_demo_loopseek h264_bframes.mp4 50 320 240 3` - 8 checks, 0 failures
- `app_loader_modes h264_bframes.mp4 50 320 240` - 8 checks, 0 failures
  (DLLs copied beside the exe, which is exactly the demo layout)
- `app_remote_mjpeg 320x240 12 frames chunk 97` and `640x360 6 frames chunk 13`
  - 7 checks each, 0 failures
- `app_tool_encode libx264 / libx265 / h264_nvenc 320x240 50 frames` - 12 checks
  each, 0 failures; `h264_nvenc` takes the CPU fallback path and still passes,
  which is the path `MPEGEncodeTool` relies on when the GPU is absent

Linux64 (FPC 3.2.2, `ppcx64`, Ubuntu 22.04), same sources:

- `tools/run_all_linux.sh` -> `ALL DONE cases=24 failures=0`
  (17 previous cases + 7 new: loopseek short/long, loader modes, encode
  libx264/libx265, mjpeg 320x240/640x360)
- loader note: on Linux the "DLL beside the exe" equivalent is
  `LD_LIBRARY_PATH=<app_test>/dll` (dlopen with a bare name searches
  `LD_LIBRARY_PATH` and the ld.so cache, not the executable directory). The
  runner sets it only for `app_loader_modes`; every other harness passes an
  explicit directory to `Load_ffmpeg`.

## Win32

- `dcc32` (Delphi 37.0, `lib\win32\release`) compiles `app_loader_modes.dpr`
  cleanly: 442080 lines, 4.99 MB code — so the 32-bit binding and the harness
  are source-compatible with the 32-bit compiler.
- It cannot run: the only 32-bit FFmpeg on this machine is major 57
  (`<temp>\ZR\Samples\binary\FFMPEG_x86\avcodec-57.dll`), while the 9.0.2 binding
  needs avcodec 63 / avformat 63 / avutil 61. The run fails honestly with
  `loaded=False` and six failed checks, no crash.
- To close it a 32-bit 9.0.2 build is required, i.e. an i686 cross build of the
  same source tree that produced the 64-bit one.

## Android

Unchanged from round one: the Delphi side has `lib\android64\{debug,release}`
RTL plus prebuilt `.a` files and `android_units` in `delphi_smoke` shows the
FFmpeg units already compile for arm64, but this machine has no SDK, NDK, adb,
emulator or java, and `ldandroid.exe` is absent (`ld-linux.exe` only). Emulator
runtime testing is therefore not possible here; compile-level arm64 coverage is.
