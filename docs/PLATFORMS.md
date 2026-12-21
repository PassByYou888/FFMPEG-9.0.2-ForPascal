# Platform status

Two verification levels are recorded here; do not mix them:

* **binding tests** - the Pascal test projects (apitest, extract_test, ...) run
  with a real FFmpeg 9.0.2 shared build;
* **prebuilt loader smoke test** - `loadtest.c` / `loadtest_posix.c` opens the
  seven libraries from `<core-lib>\ffmpeg\prebuilt\<platform>`, checks
  `av_version_info = 9.0.2`, the `h264` decoder and the `libx264` encoder.

The prebuilt packages themselves are described in
[`../prebuilt/README.md`](../prebuilt/README.md) and
[`kb/84-prebuilt-shared-libraries-20261218.md`](kb/84-prebuilt-shared-libraries-20261218.md).

- **Windows x64** — FFmpeg 9.0.2 shared library: official gyan.dev `full_build-shared` 9.0.2 (`prebuilt\win64`); Binding / test status: **verified**: 8 test projects, 0 failures; Delphi 13 (dcc64 37.0) compiles/links all seven units and the binding smoke test runs; loader smoke PASS
- **Windows x86** — FFmpeg 9.0.2 shared library: self-built `prebuilt\win32` (zig cc i686, static libx264); Binding / test status: loader smoke **PASS** under WOW64; Pascal binding not run as 32-bit
- **Windows ARM64** — FFmpeg 9.0.2 shared library: self-built `prebuilt\winarm64`; Binding / test status: structure/exports only (no ARM64 Windows host); binding not run
- **Linux x64** — FFmpeg 9.0.2 shared library: self-built `prebuilt\linux64` (zig cc, glibc 2.17 baseline, static libx264); Binding / test status: loader smoke **PASS** on Debian 13.5; FPC binding tests not yet run on Linux
- **Linux ARM64** — FFmpeg 9.0.2 shared library: self-built `prebuilt\linux-arm64`; Binding / test status: structure/exports only; binding not run
- **Linux LoongArch64** — FFmpeg 9.0.2 shared library: self-built `prebuilt\linux-loongarch64` (glibc 2.36 baseline); Binding / test status: structure/exports only; binding not run
- **FreeBSD x64** — FFmpeg 9.0.2 shared library: self-built `prebuilt\freebsd-x64`; Binding / test status: loader smoke **PASS** on FreeBSD 15.1; FPC binding tests not yet run
- **macOS x64** — FFmpeg 9.0.2 shared library: self-built `prebuilt\macos-x64` (`@loader_path`, 10.13+); Binding / test status: loader smoke **PASS** on macOS 10.13.6; FPC binding tests not yet run
- **macOS ARM64** — FFmpeg 9.0.2 shared library: self-built `prebuilt\macos-arm64` (`@loader_path`, 11.0+); Binding / test status: structure/exports only; binding not run
- **Android ARM64** — FFmpeg 9.0.2 shared library: self-built `prebuilt\android-arm64` (NDK r27c, API 21, unversioned `.so`); Binding / test status: structure/exports only; player units need desktop BASS, binding not run

## Hardware acceleration status

The single `GPU` switch (see `kb/78-gpu-switch-20261129.md`) is verified at two
different levels, and the difference matters when reading these numbers:

- **Selection policy (which backend wins on which machine)** — Windows x64: measured with synthetic device maps, 11 machines, all green; Other platforms: same policy table compiled and asserted in `app_gpu_probe`
- **Real device probing** — Windows x64: 9 device types queried on this machine, only `dxva2` creatable; Other platforms: not run: no such hardware here
- **Hardware encode success** — Windows x64: not possible here (no vendor GPU); clean CPU fallback proven; Other platforms: not run
- **Hardware decode success** — Windows x64: **yes, real DXVA2**: the player and extraction paths decode through `dxva2` and produce pixel-identical pictures to software. The reader's own frame pool still refuses the surfaces on this VM, so the file-reader path reports software there; Other platforms: not run
- **Fault tolerance (`kb/79`)** — Windows x64: measured: lying probe, explicit hardware name, injected first-picture failure, mid-stream hard errors. Writer, reader, stream reader, both players and the extract tool all fall back and keep producing the same frames; Other platforms: source-level only; cross targets compile (Delphi win32/linux64/osx64/android64) and stop at link because of missing SDKs

`app_gpu_probe` and `app_extract_tool` are part of `tools/run_all.ps1`, so
`ALL DONE cases=31 failures=0` includes the GPU switch and its tolerance
checks. `app_player1` / `app_player2` are also run once with the switch on.

## Library file names

`FFmpegLibraryFileName` in `Z.FFMPEG.Loader.inc` selects names per platform:

* Windows: `avutil-61.dll`, `avcodec-63.dll`, `avformat-63.dll`,
  `avfilter-12.dll`, `avdevice-63.dll`, `swscale-10.dll`, `swresample-7.dll`.
* Linux / FreeBSD: `libavutil.so.61`, `libavcodec.so.63`, `libavformat.so.63`,
  `libavfilter.so.12`, `libavdevice.so.63`, `libswscale.so.10`,
  `libswresample.so.7` (ELF loader also falls back to the unversioned
  `lib<name>.so`).
* macOS: `libavutil.61.dylib`, `libavcodec.63.dylib`, `libavformat.63.dylib`,
  `libavfilter.12.dylib`, `libavdevice.63.dylib`, `libswscale.10.dylib`,
  `libswresample.7.dylib` (install names are `@loader_path/...`).
* Android: unversioned `libavutil.so`, `libavcodec.so`, `libavformat.so`,
  `libavfilter.so`, `libavdevice.so`, `libswscale.so`, `libswresample.so`.

The binding itself is platform neutral apart from `AVERROR_EAGAIN`
(Darwin uses -35, elsewhere -11) and the OS error helper; both are guarded by
`{$IFDEF}` and compile under FPC and Delphi.

## What a non-Windows port still needs

1. ~~A shared FFmpeg 9.x build for the target~~ - provided under
   `<core-lib>\ffmpeg\prebuilt\` for the ten targets listed above (ABI majors
   61 / 63 / 63 / 12 / 63 / 10 / 7).
2. A test run of `apitest` and `extract_test` on that platform; they do not
   touch BASS and cover the loader, demux, decode, scale and resample paths.
   Only the C loader smoke test has been run on Linux x64, macOS x64 and
   FreeBSD x64 so far.
3. A BASS build for the target if the player units are needed.

Nothing in this repository claims those Pascal-suite steps have been done on
non-Windows hosts.