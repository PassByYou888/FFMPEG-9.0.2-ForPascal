# 73 — Linux runtime check of the 9.0.2 binding (2026-11-29)

Goal: prove the ported binding is not Windows-only. Everything below was
measured on a headless remote Linux host, not inferred.

## Environment

- **OS** — Ubuntu 22.04.5 LTS, kernel x86_64
- **user** — uid 1234, no root, no sudo
- **CPU** — 4 cores
- **system FFmpeg** — 4.x only (`libavutil.so.56`) — unusable for a 9.x binding
- **Lazarus** — absent, and not needed

## Toolchain that had to be assembled by hand

No `fpc`, no `lazbuild`, and the usual download routes were closed:

* `downloads.sourceforge.net/.../fpc-3.2.2.x86_64-linux.tar.gz` → **403**
* `ftp.freepascal.org/pub/fpc/dist/3.2.2/...` → **503**
* `archive.ubuntu.com` GET → timeout (code 000)
* `apt-get download fpc` → the image has no package lists, so no package matches

Working route: the Tsinghua Ubuntu mirror serves the pool listing, and the
`.deb` files can be unpacked **without root**:

```
https://mirrors.tuna.tsinghua.edu.cn/ubuntu/pool/universe/f/fpc/     (200, 218 KB)
curl -o x.deb <mirror>/<pkg>_3.2.2%2Bdfsg-9ubuntu1_amd64.deb
dpkg-deb -x x.deb ~/fpcroot
```

Packages that were actually needed (jammy set, `3.2.2+dfsg-9ubuntu1`):

- **`fp-compiler-3.2.2`** — `ppcx64`
- **`fp-units-rtl-3.2.2`** — `system`, `sysutils`, `classes`, `rtl-objpas` (Variants)
- **`fp-units-base-3.2.2`** — base units the RTL pulls in
- **`fp-units-misc-3.2.2`** — misc units
- **`fp-units-fcl-3.2.2`** — `SyncObjs` (fcl-base) and the FCL the projects declare
- **`fp-units-net-3.2.2`** — net units referenced by FCL
- **`fp-utils-3.2.2`** — `fpcres` (the resource compiler)
- **`libx264-dev` (x/x264 pool)** — `x264.h` + `libx264.so` for the FFmpeg build

Two details that cost time:

* `ppcx64` refuses to link anything with resources until `fpcres` is on `PATH`
  (`Error: resource compiler "fpcres" not found, switching to external mode`).
  The deb installs it as `x86_64-linux-gnu-fpcres-3.2.2`, so a symlink named
  `fpcres` is required.
* The projects are `SyntaxMode=Delphi`, so the compiler must run with
  `-Mdelphi`. Every units subdirectory has to be passed as `-Fu` (there is no
  `fpc.cfg`); `tools/build_linux.sh` builds the flag list from the directory.

## FFmpeg 9.0.2 shared libraries

`ffmpeg.org/releases/ffmpeg-9.0.2.tar.xz` is reachable (12 MB). Built locally:

```
./configure --prefix=.../ffmpeg9 --enable-shared --disable-static --enable-gpl \
            --enable-libx264 --enable-libx265 --disable-doc --disable-x86asm
```

Notes: `--disable-x86asm` avoids needing nasm; libx264 needs `PKG_CONFIG_PATH`
pointing at the unpacked `libx264-dev`, and its `.a` member must be removed so
the linker picks the shared object. Result — **the sonames match the Windows
9.0.2 build exactly**:

```
libavutil.so.61  libavcodec.so.63  libavformat.so.63
libavfilter.so.12 libavdevice.so.63 libswresample.so.7 libswscale.so.10
```

That is what makes a Linux test meaningful: the binding's exported-declaration
list is checked against the same ABI generation the user ported to.

## Source transfer

The remote host cannot see `<core-lib>`. Transfer used the existing bridge: Windows
`FileBatchUpload` → `https://aka.doubaocdn.com/s/<id>` → `curl` on the remote host.
Two limits were measured:

* a **single file above ~8 MB is rejected** (`SDK_ERROR -39972`), while 10 MB
  succeeded once and 4 MB always did — so the reliable unit is 4 MB chunks;
* `Compress-Archive` on an 18 MB `.RES` file barely helps (fonts do not compress).

Layout on the remote host mirrors the Windows relative paths, so the `.lpi` search paths
stay valid without edits:

```
linux_test/linux_home/
  ffmpeg/            binding root, zsrc/, app_test/ (apps + media + dll)
  Render/            + SoundInterfaceInBass/
  ObjectData/  h264/
```

`MemoryRaster_LargeFont.RES` (18 MB) was deliberately **not** shipped:
`Z.Define.inc` defines `SMALL_RASTER_FONT_Build_In` by default, so only
`MemoryRaster_DefaultFont.RES` (10 MB) is referenced.

## Portability problems found in the sources

1. `app_test/apptest_paths.inc` used `'..\..\dll\'` literals. On POSIX a
   backslash is an ordinary filename character, so `ExpandFileName` returned the
   string unchanged and every lookup failed. Fixed with `PathDelim` constant
   expressions, plus a POSIX absolute-path check in `AppTest_Resolve`
   (`ARelativePath[1] = PathDelim`). Windows output is unchanged — the rebuilt
   Windows reader still reports `failures=0`.
2. The Z sources include files through Windows separators: 324 ×
   `{$I ..\Z.Define.inc}` and 7 × `{$I ..\h264\Z.h264.Platform.inc}`. These are
   auto-generated/legacy and were **not** rewritten in the repo; the Linux copy
   normalises them with `sed` during staging. Upstream fix, if wanted: use `/`
   everywhere, it is valid for FPC and Delphi on Windows too.

## Two real defects that only Linux exposed

Both were SIGSEGV during shutdown, after every check had already passed
(`failures=0`, then `Segmentation fault`, exit code 139). They are POSIX-only
paths, so Windows never showed them.

### a) `Z.Sound.Bass.API` unloaded libbass in its finalization

`finalization ... UnloadLibrary(FBassDLL)` ran as the last code of the process.
With `FBassDLL = 0` (headless environment, `BASS_Init` fails, "BASS driver not available")
the unload call itself crashed inside `ld-linux`. Fault address resolved into
`/usr/lib/x86_64-linux-gnu/ld-linux-x86-64.so.2` (`r-xp` mapping).

Fix (POSIX branch only): drop the handle, never `dlclose`:

```pascal
{$IFDEF MSWINDOWS}
FreeLibrary(FBassDLL);
FBassDLL := 0;
{$ELSE}
FBassDLL := 0;   // see the comment in the unit: exit reclaims the mapping
{$ENDIF}
```

### b) `Free_ffmpeg` unmapped libav* under running worker threads

Even with (a) fixed, `Player1`/`Player2` still died at exit while the
single-threaded reader did not. Instrumenting the teardown showed the crash came
after `Free_ffmpeg`, and `ldclose` of `libav*.so` is the only step that can turn
a live thread into a wild jump. Players do their decode/convert work on worker
threads that outlive the unit finalization.

Fix: in `Z.FFMPEG.Loader.inc`, `Free_ffmpeg` keeps the mapping on POSIX and only
forgets the handle. The OS reclaims it at process exit; the loader keeps
Windows' `FreeLibrary` behaviour unchanged.

Verification of both: `app_player1` / `app_player2` go from `exit=139` to
`exit=0`, and a full Linux run is green.

## Linux results

`tools/build_linux.sh` → all six harnesses compile (0 errors).
`tools/run_all_linux.sh` →

```
===== readers =====
[PASS] app_media_reader h264_bframes.mp4 50 320 240
[PASS] app_media_reader h265.mp4 50 320 240
[PASS] app_media_reader long_30fps.mp4 300 640 360
[PASS] app_media_reader raw_h264.264 50 320 240
[PASS] app_media_reader raw_h265.265 50 320 240
===== players =====
[PASS] app_player1 h264_bframes.mp4 50 320 240 audio
[PASS] app_player1 raw_h264.264 50 320 240
[PASS] app_player1 raw_h265.265 50 320 240
[PASS] app_player2 h264_bframes.mp4 50 320 240 audio
[PASS] app_player2 raw_h264.264 50 320 240
[PASS] app_player2 raw_h265.265 50 320 240
===== writers =====
[PASS] app_encode libx264 encode_libx264.h264
[PASS] app_encode libx265 encode_libx265.h265
[PASS] app_mjpeg
===== live (rtsp/rtmp) =====
[PASS] app_live rtsp://127.0.0.1:8554/live 4 tcp 25
[PASS] app_live rtsp://127.0.0.1:8554/live 3 udp 25
[PASS] app_live rtmp://127.0.0.1:1935/live 3 tcp 25
ALL DONE cases=17 failures=0
```

Timeline numbers agree with the Windows measurements, which is the point:

* mp4 with audio: `last pts 1.960`, wall 1957 ms (Windows: 1.960 / 2140 ms)
* raw `.264` / `.265`: `last pts 2.000`, wall 1957 ms, `frame rate 25.000`,
  `total frames 0` (= unknown, not empty) — the raw-stream fixes hold on Linux
* encoded streams are valid: `ffprobe` reports `h264`/`hevc`, 320x240
* live: 100 frames in 4.7 s at 25 fps over RTSP/TCP, RTSP/UDP and RTMP, zero PTS
  regressions

Windows regression after porting both fixes back (full rebuild, not a delta):

* `app_test/tools/run_all.ps1` → `ALL DONE cases=27 failures=0`
* `ffmpeg_test/tools/build_all_tests.ps1` → `ALL DONE failures=0`, every project
  on the way (`apitest checks=418 failures=0`, `base_probe`, `reader_test`,
  `extract_test`, `player1_test`, `player2_test`, `datamarshal_test`)
  Log: `ffmpeg_test/tools/regress_linux_guards.log`.

The earlier `Segmentation fault` never appeared on Windows, before or after these
edits: the changed branches are `{$IFDEF POSIX}`-only.

## Deliberately not covered here

* `app_delphi_*`: they need the Delphi Linux64 compiler plus the Linux SDK; not
  present in either environment, so Linux runtime proof is FPC-only.
* Android runtime: unchanged from `71-posix-android-delphi-20261129.md`; there is
  no NDK/device, and the BASS POSIX-Delphi `GetProcAddress` blocker still stands.
* `real_demo_clip.mp4` (487 frames, 540x960, 8 MB) was left out of the transfer
  because of the 4 MB chunk routine; the Player2 real-clip case therefore still
  runs on Windows only.
* Audio output: this environment has no sound device, so `BASS_Init` fails and the players
  run in their documented "silent audio" mode. Audio **decoding** is still
  exercised (87 AAC frames counted on the mp4 case).
