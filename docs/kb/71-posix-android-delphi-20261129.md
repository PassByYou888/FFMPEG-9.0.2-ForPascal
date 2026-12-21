# 71 — POSIX loader, Delphi harnesses, Android reality check (2026-11-29)

Stage note for the 9.0.2 port. Everything below was executed on this machine;
nothing is inferred from documentation.

## 1. What changed in `<core-lib>\ffmpeg`

### 1.1 Z.FFMPEG.Loader.inc — POSIX branch

Before this change `LibOpenFile` / `LibSymbol` / `LibCloseHandle` only had
`LoadLibrary` / `GetProcAddress` / `FreeLibrary`. FPC got away with it because
`Dynlibs` exports the same names, but a Delphi Android build had no way to
compile the binding at all. Now:

- **FPC (all)** — open: `Dynlibs.LoadLibrary`; symbol: `GetProcedureAddress`; close: `UnloadLibrary`
- **Delphi Windows** — open: `LoadLibrary`; symbol: `GetProcAddress`; close: `FreeLibrary`
- **Delphi Android** — open: `dlopen` (`libdl.so`); symbol: `dlsym`; close: `dlclose`
- **Delphi macOS** — open: same, via `libSystem.B.dylib`
- **Delphi Linux** — open: same, via `libdl.so.2`

Also:
* `FFmpegLibraryFileName` now returns `libavutil.so` (no version) on Android,
  because APKs ship unversioned libraries; Linux keeps `libavutil.so.61`.
* `Load_ffmpeg` retries with the unversioned name on other ELF systems before
  logging a failure, so a distribution that ships either spelling works.
* `FFmpeg_Last_OS_Error` returns 0 on Delphi POSIX: `dlopen` has no
  thread-local error code, the diagnostic lives in `dlerror()` and is stateful.
  Printing a stale `errno` would have been a lie in the load log.

Verification:
```
dccaarm64 -M -Q -U<android64 RTL> -NSSystem;Xml;... Z.FFMPEG.pas   -> exit 0, no hints
dcc64     -M -Q -U<win64 RTL>     -NSSystem;Xml;... Z.FFMPEG.pas   -> exit 0
FPC full suite (8 projects)                                        -> ALL DONE failures=0
```

### 1.2 Delphi RTL resolution (a trap worth recording)

`dccaarm64 Z.FFMPEG.pas` first failed with `Unit 'SysUtils' not found` even
though `lib\android64\release` contains 1268 `.dcu`. Reason: Delphi 37 stores
`System.SysUtils.dcu`, and the short name resolves only through the unit scope
list. Passing `-NSSystem;Xml;Data;Datasnap;Web;Soap;System.Win;Winapi;Vcl;FMX`
fixes it. The `.dproj` files written for this stage carry that list.

## 2. Delphi harnesses (new)

`app_test\app_delphi_reader`, `app_delphi_player2`, `app_delphi_encode`:
the same contracts as their FPC twins, built with `dcc64` through
`tools\build_delphi.ps1` (search paths injected on the command line, relative
to the project; the `.dproj` stays path-free as the user requires).

Results on this machine:

- **`app_delphi_reader h264_bframes.mp4 50 320 240`** — failures=0 (50 frames)
- **`app_delphi_player2 h264_bframes.mp4 50 320 240 audio`** — failures=0, 50/50 updates, 1985 ms, bass available
- **`app_delphi_player2 real_demo_clip.mp4 487 540 960`** — failures=0, 487/487 updates, 16.27 s (the case that crashed before the `CopyBGRAFrame` fix)
- **`app_delphi_encode libx264 …`** — failures=0, 14379 bytes — byte-identical to the FPC run
- **`app_delphi_encode libx265 …`** — failures=0, 16011 bytes — byte-identical to the FPC run

The identical byte counts are the useful signal: the two toolchains drive the
same encoder through different RTL paths and land on the same bitstream.

Two FPC-isms had to be replaced in the `.dpr` files:
* `BoolToStr(b, 'yes', 'no')` does not exist in Delphi (that overload is FPC
  only) — a local `BoolText` helper is used;
* `TMRaster.PixelPointers[]` is not in the Delphi build of `Z.MemoryRaster`;
  `ScanLine[]` (PRColorArray) is, and is the safe form anyway.

## 3. Android: what is proven, what is not

Proven (compile level, `dccaarm64`):

* binding, `Reader`, `Writer`, `ExtractTool`, `DataMarshal` compile clean.

Blocked: `Player1` / `Player2`, because `Z.Sound.Bass.API.pas` (`<core-lib>`\Render\
SoundInterfaceInBass) uses `DynLibs` on POSIX and assigns untyped
`GetProcAddress` results to 96 typed procedure variables — legal in FPC,
rejected by Delphi. Fixing it is a BASS-wrapper task (one POSIX-Delphi branch
plus 96 explicit casts), not part of the FFmpeg binding, and it cannot be
tested here.

Impossible on this machine: runtime on a device. No SDK/NDK, no emulator, no
device; linking already stops at `ldandroid.exe`. The honest statement to the
user is "compiles for Android64, runs nowhere yet".

## 4. Runner and docs

* `tools\run_all.ps1` — builds and runs every harness, starts and stops
  mediamtx for the live cases, prints `ALL DONE cases= failures=`.
* `app_test\README.md` — layout, per-program contract table, the traps
  (`--build-mode` breaks lazbuild unit paths, stale `.ppu` internal errors,
  mediamtx v1.0 path declaration, `OpenCodec('mjpeg')` vs `OpenJPEGCodec`),
  and the Android status above.

## 6. RTMP first-frame budget was a GOP artefact, not a reader defect

First RTMP run failed with `first frame arrived ... 12125 ms` against a 12 s
budget, while ffprobe pulled the same URL in 5.3 s. Cause: the pusher had no
`-g`, so x264's default key interval (250 frames = 10 s at 25 fps) decided
when a late-joining client could decode anything. The server and the reader
were fine; the harness measured the encoder's GOP.

Fix: the runner now publishes with `-g 25`. After that, rtsp tcp, rtsp udp and
rtmp all pass in the same window (`cases=3 failures=0`). The RTMP case is also
part of `run_all.ps1` now, with its own FLV publish, because the protocol is
chosen by the URL.

## 5. The user's own Player2 demo still compiles

`<demos>\_112_ffmpeg_and_bass_VideoPlayer\ffmpeg_and_bass_VideoPlayerFrm.pas` is the
form that drives `Z.FFMPEG.Player2` in production. Compiled with `dcc64`
against `<core-lib>\ffmpeg` (plus the Z tree it needs) it returns **exit 0**, so the
ported binding keeps the API and the unit names the demo expects.

Dependency set that had to be on the search path (recorded because it is
non-obvious and the IDE global path is empty here):

```
<core-lib>\ffmpeg           binding + Z.MediaCenter / Z.MemoryRaster mirrors
<core-lib>\ffmpeg\zsrc      remaining Z core units, and Z.Define.inc
<core-lib>\Render           raster / draw engine sources
<core-lib>\Render\SoundInterfaceInBass
<core-lib>\Render\DrawInterfaceInFMX   Z.DrawEngine.SlowFMX
<core-lib>\ObjectData       Z.MediaCenter, Z.ZDB2
<core-lib>\h264
<demos>\_88_DNN_Dog      StyleModuleUnit (the demo's data module)
<core-lib>\                 Z.Define.inc fallback
```

`-I` must include `<core-lib>\ffmpeg\zsrc` and `<core-lib>`; `-U` alone does not satisfy
`{$I Z.Define.inc}`.

## 7. Final state

`tools\run_all.ps1` end to end: `ALL DONE cases=22 failures=0`
(FPC 10, Delphi 7, live 3; the Delphi build steps are counted as cases too).

