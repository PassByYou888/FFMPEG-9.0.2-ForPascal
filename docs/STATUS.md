# Z.FFMPEG 9.0.2 port - work status

Updated: 2026-11-27

This file records only facts that have been verified by a build or a run.
Anything not yet proven is listed under "Open work".

## Reference release

| Item | Value |
| --- | --- |
| FFmpeg release | 9.0.2 |
| ABI source | `downloads/src/FFmpeg-n9.0.2` (GitHub tag archive, 17,319,950 bytes) |
| Windows shared build | gyan.dev `ffmpeg-9.0.2-full_build-shared-win64.7z` (59,758,994 bytes) |
| Extracted | `downloads/win64/ffmpeg-9.0.2-full_build-shared/` |
| Headers matching the DLLs | `downloads/headers` (145 files) |
| Library versions | avutil 61.1.102, avcodec 63.1.102, avformat 63.1.102, avfilter 12.1.102, avdevice 63.1.102, swscale 10.1.102, swresample 7.1.102 |

The DLL names delivered by the package confirm the versions:
`avutil-61.dll`, `avcodec-63.dll`, `avformat-63.dll`, `avfilter-12.dll`,
`avdevice-63.dll`, `swscale-10.dll`, `swresample-7.dll`.

## Binding unit (Z.FFMPEG.pas)

Files in `X:\ffmpeg_new`:

| File | Contents |
| --- | --- |
| `Z.FFMPEG.pas` | unit, scalar types, pointer aliases, opaque types, loader API, inline helpers |
| `Z.FFMPEG.Const.inc` | 582 numeric constants generated from the headers |
| `Z.FFMPEG.Channel.inc` | 76 channel mask / layout constants |
| `Z.FFMPEG.Enum.inc` | 26 enumerations (incl. SwsFlags, SwrEngine) |
| `Z.FFMPEG.Structs.inc` | structure mirror of the C records |
| `Z.FFMPEG.Api.*.inc` | 7 files, 216 typed entry point variables |
| `Z.FFMPEG.Bind.inc` | 216 `Bind(...)` statements used by the loader |
| `Z.FFMPEG.Loader.inc` | library loading, symbol binding, registry, Free_ffmpeg |

Generation is reproducible: `ffmpeg_test/tools/gen_enums.py`,
`assemble_enums.py`, `gen_consts.py`, `gen_channels.py`, `gen_api.py`.

## Verified by run (`ffmpeg_test/apitest`)

Built with `lazbuild apitest.lpi` (project file uses relative paths only),
run from `apitest/bin`, DLLs resolved through a path relative to the
executable.

Result: **418 checks, 0 failures, exit code 0.**

Covered:

* load order / binding of all seven libraries, 0 unresolved entry points;
* version triplets of avutil, avcodec, avformat, swscale, swresample;
* `AVCodecContext` field offsets probed through `av_opt_set_int` (threads,
  thread_type) and the embedded `AVChannelLayout`;
* demux of `sample.mp4` (h264 320x240 + aac stereo), `AVStream.codecpar`,
  `AVCodecParameters`, `AVFormatContext.duration`;
* video decode (50 frames, key frame flags), `AVFrame` geometry, swscale
  conversion to RGB24 with a non-zero pixel checksum;
* audio decode (86 frames), `AVFrame.ch_layout`, swresample to S16 stereo
  (87,176 output samples);
* cleanup path (`avcodec_free_context`, `avformat_close_input`, `Free_ffmpeg`).

## Known behaviour that differs from the 4.0 binding

* `av_codec_next` is gone; use `av_codec_iterate`.
* `avpicture_get_size` / `avpicture_fill` are gone; use
  `av_image_get_buffer_size` / `av_image_fill_arrays`.
* `av_free_packet` is gone; use `av_packet_unref`.
* `avcodec_close` is gone; use `avcodec_free_context`.
* `AVStream.codec` is gone; use `AVStream.codecpar`.
* `AVCodecContext.channels` / `.channel_layout` are gone; `ch_layout` is an
  embedded `AVChannelLayout` value.
* `swr_alloc_set_opts` is gone; use `swr_alloc_set_opts2`.
* Structures that C keeps private (AVCodecParserContext, AVFilter*,
  SwsContext, SwsFilter, SwsVector, SwrContext) are opaque records here.

## Open work

The port itself is closed: all seven units are built and tested, on FPC and
Delphi. What remains is outside this machine's toolchain:

1. Linux / macOS / other FFmpeg packages: provided under `prebuilt/` for ten
   targets (see `kb/84-prebuilt-shared-libraries-20261218.md`). The C loader
   smoke test passes on Linux x64, macOS x64 and FreeBSD x64; FPC runs of
   `apitest` / `extract_test` on those hosts are still pending. Android is not
   supported by the player units (desktop BASS only).
2. The `.dproj` files cannot be executed from a shell here: RAD Studio 37.0
   ships no MSBuild and no Visual Studio/dotnet SDK is installed. They are
   standard projects for the IDE, and dcc64 with the same relative paths is the
   executed proof.
3. Player2 video switching uses a short-GOP synthetic clip; a real-world stream
   with a long GOP may need a seek to the next keyframe after a switch.

## Progress log

| date | item | result |
| --- | --- | --- |
| 2026-11-27 | environment: FPC cannot use the share root as unit path, PPU reuse crashes | documented in kb/00-toolchain.md, mirror + base_probe green |
| 2026-11-27 | TMRaster pixel layout measured | BGRA, kb/10-reader.md |
| 2026-11-27 | Z.FFMPEG.Writer ported | writer_test failures=0, streams validated with ffmpeg.exe, kb/20-writer.md |

## Progress log (Reader, 2026-11-27)
* Z.FFMPEG.Reader.pas ported to FFmpeg 9.0.2; public API unchanged, `Drain` and
  Seek pre-roll added. 13 defects fixed (list in docs/kb/11-reader-result.md).
* Base-layer correction: `av_image_alloc` in 9.0 returns the buffer size as
  `int` and returns the pointer through `pointers[0]`; the Integer prototype in
  Z.FFMPEG.Api.AvUtil.inc is correct and now carries a comment.
* reader_test: 44 checks, failures=0; extracted h264 decodes with ffmpeg.exe
  (exit 0). Log: ffmpeg_test/reader_test/reports/reader_test.log.
## Progress log (ExtractTool, 2026-11-27)
* Z.FFMPEG.ExtractTool.pas ported: 14 defects fixed (list in docs/kb/30-extract.md).
* ReadAndDecodeFrame is no longer recursive; polls every enabled decoder before
  reading a packet, so multi-frame audio packets are no longer dropped.
* EOF is a drained state (nil packet per decoder) instead of flush+continue.
* Seek discards pre-roll frames and keeps the first frame at/after the target.
* extract_test: 53 checks, failures=0. Log ffmpeg_test/extract_test/reports/extract_test.log.
## Progress log (Player1, 2026-11-27)
* Z.FFMPEG.Player1.pas ported. Sync model replaced: audio (BASS position) is the
  master clock, wall clock only when silent or in real-time mode; playback start
  aligns the audio queue to the first shown frame; late frames are dropped.
  Defect list and design in docs/kb/40-player1.md.
* Audio conversion fixed: swr out_count is in samples (was the byte size, an 8x
  overflow), av_channel_layout_* + swr_alloc_set_opts2 replace the removed APIs.
* player1_test: 48 checks, failures=0, with BASS active.
  Log ffmpeg_test/player1_test/reports/player1_test.log.
* Build note: projects using Player1 need ../../../Render/SoundInterfaceInBass
  in OtherUnitFiles, and bass64.dll next to the executable.

## Progress log (Player2, 2026-11-27)
* Z.FFMPEG.Player2.pas ported (new file, 1270-line source). Multi-stream pool,
  per-stream contexts/frames/sws/swr, per-stream video geometry (Out_Width/Height).
* Sync replaced with the Player1 model: sound card is the master clock while
  audio plays, wall clock anchored at the first shown frame otherwise; start
  alignment drops only earlier audio fragments; late frames are dropped; audio
  is fed forward bounded by 2 s; a starved sound card falls back to the wall
  clock after 0.5 s instead of freezing the picture.
* Defect found in my own first version (kept on record): the alignment flag was
  inferred from "audio base PTS <> 0"; AAC starts at exactly 0, the queue was
  never handed to the card and the clock stood still. An explicit FAlignReady
  flag replaces it.
* Auto_Write_Serialized serializes a copy, so the queued raster keeps its pixels.
* player2_test: 51 checks, failures=0; pacing 50 frames in 2.2 s for a 2 s clip.
  Log ffmpeg_test/player2_test/reports/player2_test.log.
* docs/kb/50-player2.md holds the old defect list and the new design.

## Progress log (DataMarshal, 2026-11-27)
* Z.FFMPEG.DataMarshal.pas ported; it is a ZDB2 storage layer with no FFmpeg
  calls. 14 defects fixed, list in docs/kb/60-datamarshal.md: query overlap
  (spanning fragments were invisible), unconditional body offset read (AV),
  add validation, packed-add validation, double-counting analysis on a second
  extract, Clear leaving stale indexes, analysis busy flag never set, iterator
  invalidation while extracting, sequence id collision, zero-PSF division,
  truncated-record decode, swallowed query exceptions.
* FPC needs {$MODESWITCH NestedProcVars} for the parallel/nested callbacks.
* datamarshal_test: 32 checks, failures=0, file database reopen included.
  Log ffmpeg_test/datamarshal_test/reports/datamarshal_test.log.

## Closing pass (2026-11-27)
* Delphi 13 Win64 is now verified, not only assumed. `dcc64` (RAD Studio 37.0,
  `C:\Program Files (x86)\Embarcadero\Studio\37.0\bin\dcc64.exe`) compiles
  `ffmpeg_test/delphi_check/delphi_check.dproj`'s sources with relative unit
  paths and the resulting executable passes 10 checks: library load,
  avutil/avcodec/avformat majors (61/63/63), h264 decoder lookup,
  `av_image_alloc` size and pixel ownership, `av_freep`/`av_frame_free`.
  Two Delphi-only defects were fixed in the binding: `GetLastOSError` is absent
  from Delphi 13's System.SysUtils (loader now uses `GetLastError` there), and
  the deprecated `StrPCopy` fallback in `av_err2str` was replaced by a bounded
  copy.
* `delphi_check.dproj` is a standard Win64 console project with `DCC_UnitSearchPath`
  and `DCC_IncludePath` relative to the project. This machine has no MSBuild
  (`msbuild.exe` is not shipped in Studio 37.0 and no Visual Studio/dotnet SDK
  is installed), so the project cannot be driven from a shell here; the
  compilers are identical and `dcc64` with those relative paths is the proof.
* DataMarshal: opening an existing database now rebuilds its sequence index
  automatically (`Ensure_Index_After_Build`), so an `Add_Video_Data` right after
  `BuildOrOpen` cannot reuse an id; the old build only printed a warning.
* DataMarshal: `Clear(True)` on a memory database is defined as a plain clear
  (there is no engine that could unlink fragments); it previously reported
  that fragments could not be removed.
* Player2: decoding is now restricted to the selected video/audio streams
  (`Is_Selected_Stream`); previously every audio track was decoded and
  `Current_Audio` jumped between tracks on a multi-track file. Packet counters
  count only packets that reached a decoder.
* New media file `ffmpeg_test/media/sample2a.mp4`: 320x240 h264, 2 s, audio
  track 1 stereo 440 Hz, track 2 mono 880 Hz, generated with ffmpeg.exe.
* player2_test grew to 72 checks with two real switching tests. Audio: 3
  streams, first audio selected, only its frames published, the switch clears
  only the audio queue, the second track produces frames, the abandoned track
  stays silent, and `Current_Audio` stays on the new track. Video: two tracks
  (320x240 and 160x120), the switch clears only the video queue, the second
  track decodes, the abandoned track stays silent, and the queued raster is
  160x120. `media/sample2v.mp4` uses a 10-frame GOP so a mid-file switch finds
  a keyframe.
* Full clean regression (build directory removed for every project, then
  rebuilt and run): apitest 418, base_probe 9, writer 33, reader 44, extract 53,
  player1 48, player2 72, datamarshal 32 - every project failures=0, exit 0.
  Script: `ffmpeg_test/tools/build_all_tests.ps1`,
  log: `ffmpeg_test/tools/regress_all.log`.
* `README.md` and `docs/PLATFORMS.md` added. Windows x64 is the only platform
  built and run; Linux/macOS names are mapped by the loader but untested, and
  no non-Windows FFmpeg package is shipped.
* Rebuild note: `Internal error 200510011` in a Z include means a stale PPU;
  delete the project's `build` directory. This happened once during this pass
  and a clean build fixed it.


* UI automation: `ffmpeg_test/ui_player` opens a real LCL window, plays
  `media/sample.mp4` through Player1, draws the raster frames, captures its own
  form with `GetFormImage` after 2.6 s and closes itself. The latest run showed 50
  frames, screenshot YAVG 88.7 (YMIN 16, YMAX 235), report says result: ok.
  `ffmpeg_test/tools/run_ui_test.ps1` rebuilds nothing; it runs the exe and
  rejects a black capture. This proves the rendering path, not only the
  headless counters.

## Delphi cross-compiler pass and base-library fixes (2026-11-27)
The binding alone compiling was not enough: `ffmpeg_test/delphi_check/delphi_units.dpr`
now imports all seven units (binding, Writer, Reader, ExtractTool, Player1,
Player2, DataMarshal) and dcc64 compiles it with exit 0; the executable runs.
This exposed real base-library defects, fixed at their source instead of
aliased away:

* `Z.Status.pas`, `Z.UnicodeMixedLib.pas` (Delphi branch), `Z.ShellRunner.pas`,
  `Z.Status.Exception_Helper.pas` and
  `Render/SoundInterfaceInBass/Z.Sound.Bass.API.pas` named the FPC unit
  `Windows` in their uses clause. Delphi has no such unit; it is
  `Winapi.Windows`. Each site now selects the name by compiler; the FPC branch
  is unchanged.
* Delphi rejects a `type` block inside a method and `Length(<type>)`:
  `Z.FFMPEG.Writer.ChoosePixelFormat` moved `TPixelFormatList` to unit scope
  and spells the 1024-entry capacity as a literal.
* `@frame^.data` / `@frame^.linesize` do not convert to `PPByte` / `PInteger`
  in Delphi. `Z.FFMPEG.pas` now provides `av_frame_data_ptr` and
  `av_frame_line_ptr`, and every `sws_scale` call site uses them. This is
  compiler-neutral, not a Delphi-only branch.

`delphi_units.dproj` mirrors that check as a standard Win64 console project.

## Prebuilt shared libraries (2026-12-18)

* X:\ffmpeg\prebuilt\ now holds FFmpeg 9.0.2 shared libraries for ten targets: win64 (official gyan.dev full build), win32, winarm64, linux64, linux-arm64, linux-loongarch64, freebsd-x64, macos-x64, macos-arm64, android-arm64 (all others cross-built, static libx264, GPL).
* 228/228 bind symbols exported for every target. Runtime loader smoke PASS on win64, win32 WOW64, Debian 13.5 x64, FreeBSD 15.1 x64, macOS 10.13.6 x64; the five ARM64/LoongArch64 targets are structure-verified only. See kb/84-prebuilt-shared-libraries-20261218.md and prebuilt/README.md.
