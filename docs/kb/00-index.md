# Knowledge base index

Working notes for the FFmpeg 9.0.2 port. Every entry records what was
**verified by a build or a run**, and separates verified facts from open
questions.

- **`00-toolchain.md`** — Compiler/IDE layout, the network share unit-path defect, the mirror workaround, build recipe
- **`10-reader.md`** — Z.FFMPEG.Reader.pas: purpose, dependencies, deprecated API, defects found, port plan
- **`11-reader-result.md`** — Reader port result: new surface, 13 fixed defects, what tests proved, test coverage
- **`20-writer.md`** — Z.FFMPEG.Writer.pas: defects, base-layer changes, test coverage
- **`30-extract.md`** — Z.FFMPEG.ExtractTool.pas: polling read loop, drain state, defects
- **`40-player1.md`** — Z.FFMPEG.Player1.pas: clock model, the 8x swr overflow, defects
- **`50-player2.md`** — Z.FFMPEG.Player2.pas: multi-stream pool, old sync defects, new clock design, the "first play silent" fix
- **`60-datamarshal.md`** — Z.FFMPEG.DataMarshal.pas: ZDB2 storage layer, 14 logic defects, auto index, test plan
- **`55-player3.md`** — Z.FFMPEG.Player3.pas: MiniAudio output, lazy device + backend choice, clock defects found, 7-test verification table
- **`56-player3-live.md`** — Player3 on live sources: interruptible read, read timeout, reopen + attach, media clock that ignores silence, confirmed timeline breaks, A/V numbers for steady state and for a killed source
- **`70-baseline-20261129.md`** — MD5 evidence for units documented as ported but missing on disk
- **`71-posix-android-delphi-20261129.md`** — POSIX loader branch, Android compile status, BASS-Delphi blocker
- **`72-player1-symmetry-20261129.md`** — Player1 timeline symmetry fix (raw streams), before/after numbers
- **`73-linux-runtime-20261129.md`** — Linux run: hand-built FPC toolchain, local 9.0.2 build, two POSIX-only crash fixes, 17/17 green
- **`../STATUS.md`** — Current state of the binding unit and its self test
- **`../PLATFORMS.md`** — What is verified per platform, library names, what a port still needs
- **`../../prebuilt/README.md`** — Prebuilt shared library directories, origins, build flags, verification matrix
- **`../../README.md`** — Layout, build recipes (FPC and Delphi), test table, changed behaviour

API facts that cost real time and must not be re-learned the hard way:

* **Delphi 13** does not declare `GetLastOSError` in `System.SysUtils`; use
  `GetLastError` (Winapi.Windows) under Delphi and keep `GetLastOSError` for FPC.
  `StrPCopy` is deprecated there as well; copy with an explicit length.
* **`av_image_alloc` changed in 9.0**: returns `int` (buffer size) and writes the
  pointer into `pointers[0]`; it does **not** return the buffer. Treating the
  return value as a pointer corrupts the heap silently.
* `AVStream` has no `codec` field: use `codecpar` + a context you own.
* `avcodec_receive_frame` returns `AVERROR_EOF` when drained; never `continue`
  on it.
* `AVERROR_EAGAIN` is `-11` on Windows/Linux, `-35` on Darwin; the constant is
  platform-split in `Z.FFMPEG.Const.inc`.

Rules used while writing these notes:

* One file at a time. A unit is only marked ported after it compiles and after
  a test program actually exercises it.
* Anything that looks like a bug in the *base* library (Z library, FPC, FFmpeg
  binding) is written down here immediately instead of being worked around
  silently.
* Numbers (line counts, polled values, sample counts) are copied from real
  tool output, never estimated.
- [74](74-second-round-20261129.md) second-round deep test: four real usage patterns, Win64 + Linux64, Win32 compile-only
- [75](75-win32-20261129.md) Win32 i686 FFmpeg 9.0.2 via zig cc; 32-bit harness all green; x264 -mstack-alignment=64 root cause
- [76](76-android-20261129.md) Android arm64: compile-level pass, link blocked by missing ldandroid.exe
- [77](77-macos-20261129.md) macOS x86_64 via zig cc: 7 @rpath dylibs, 216/216 symbols, dccosx64 4x223 objects, DARWIN/MACOS macro bug fixed
- [78](78-gpu-switch-20261129.md) one GPU switch for every vendor: probe-based ranking, encoder/decoder fallback, what is measured vs. policy only
- [79](79-gpu-tolerance-20261129.md) the GPU switch as a fault-tolerance contract: every failure point, injected faults, pixel-identical fallbacks, platform matrix
- [80](80-live-push-pull-20261215.md) live push/pull: BGRA vs RGBA settled by field order, three publisher defects (IfThen, pacing, post-close duration), the receiver read timeout that never existed (`stimeout` renamed), and the two LCL demos with measured numbers
- [81](81-live-push-unattended-20261215.md) unattended push: the PTS no longer jumps by the outage length (rebase in Try_Reconnect), the status queue that never drained, a supervisor whose two first defects were found by measuring it, and the append-only log that survives a kill - with the soak numbers
- [82](82-live-pull-present-20261215.md) live pull presentation: it was never OpenGL - the demo's own 66 ms repaint gate, HALFTONE's 10.7 ms StretchBlt, and a TTimer that really fires 32/s; worker-driven QueueAsyncCall takes the window from 16.5 to 23.8-25.6 fps at 25 fps source

- [83](83-live-pull-opengl-present-20261215.md) RTSP pull drawn by the ZEngine OpenGL control instead of GDI: presented 12.5 fps against the GDI baseline's 23.8 on this GPU-less host, because `GL_RENDERER` is `GDI Generic` and its textured fill runs at ~11 Mpixel/s (proved by the 100/70/50 % scale sweep); plus three library fixes - per-frame `glDeleteTextures`, the per-call upload realloc and clamp, and a `MaxTexture` property that read a cache field and reported 0 before the first upload
- [84](84-prebuilt-shared-libraries-20261218.md) FFmpeg 9.0.2 prebuilt shared libraries for ten targets under `<core-lib>\ffmpeg\prebuilt\`: only win64 has an official 9.0.2 shared package (gyan.dev GPL v3); win32/winarm64/linux64/linux-arm64/linux-loongarch64/freebsd-x64/macos-x64/macos-arm64/android-arm64 cross-built with zig cc 0.17.0 + static libx264 0.164.x; 228/228 bind symbols everywhere; runtime PASS on win64, win32 (WOW64), Debian 13.5, FreeBSD 15.1 and macOS 10.13.6; the other five are structure-verified only; build pitfalls (cpu name, sysctl/glibc header, -L/-l expansion, x264 PIC on FreeBSD, @loader_path, NDK libm, x264 .depend limit)
- [85](85-abi-struct-layout-20261218.md) ABI record layout audit across the ten prebuilt targets: 32 records / 491 fields per target match C headers exactly (0 offset/sizeof/align mismatches); `AVIOContext.checksum` (`TCLong`) is the only platform-dependent field (4 bytes on Windows, 8 on LP64; sizeof 200 win64 vs 208 LP64 vs 136 win32); FPC 3.2.2 Win64 and Delphi 13 Win64/Win32 actual compiler probes match too
- [86](86-abi-struct-layout-details-20261218.md) Complete detailed ABI layout results: full 32-record `sizeof`/alignment table (win32 / win64+winarm64 / LP64), all 491 field offsets per ABI class, `TAVIOContext` field-by-field table, win32 pointer-size differences, Pascal compiler probe validation, field-name mapping table
