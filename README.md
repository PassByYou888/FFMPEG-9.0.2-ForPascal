# FFmpeg 9.0.2 for Pascal

> **Z 系开源项目导航**：本项目属于 Z 系开源生态。项目入口 [zpascal.net/capability/ffmpeg-binding.html](https://zpascal.net/capability/ffmpeg-binding.html) · 能力与下载总览 [zpascal.net](https://zpascal.net/) · 桌面工作台 [Z-Studio](https://zpascal.net/zstudio.html) · 开源主页 [GitHub @PassByYou888](https://github.com/PassByYou888) · 问题反馈 [Issues](https://github.com/PassByYou888/FFMPEG-9.0.2-ForPascal/issues)


> **Development philosophy: human-centered, AI-assisted.** All of Lao Zhang's projects follow this principle: without AI, people can still competently take over and continue the existing development. For example, you can take a repository's code and carry on development completely independently of AI, relying on the source code, documentation and standard engineering workflows; AI is a force that accelerates development, not a barrier to taking over a project.

Pascal bindings, media units, documentation, and ready-to-load FFmpeg 9.0.2 shared libraries for ten target platforms.

The binding is a dynamic-loading transcription of the FFmpeg 9.0.2 C ABI (avutil 61, avcodec 63, avformat 63, avfilter 12, avdevice 63, swscale 10, swresample 7). Nothing is linked statically: the application loads the seven shared libraries at run time with `Load_ffmpeg(dir)`.

---

## What is in this repository

- `Z.FFMPEG.pas` and `Z.FFMPEG.*.inc` — types, constants, structures, seven API include files, binder and loader.
- `Z.FFMPEG.Writer.pas` — H.264 / MJPEG encoder, frame index, flush, codec options, hardware fallback.
- `Z.FFMPEG.Reader.pas` — demux and decode with per-stream outputs, drain, seek pre-roll.
- `Z.FFMPEG.ExtractTool.pas` — symmetric per-stream video and audio extraction.
- `Z.FFMPEG.Player1.pas` / `Z.FFMPEG.Player2.pas` / `Z.FFMPEG.Player3.pas` — single-stream and multi-stream players, audio-master clock, BASS output.
- `Z.FFMPEG.DataMarshal.pas` — ZDB2 storage of H.264 fragments with time queries.
- `Z.FFMPEG.GPU.pas` and `Z.FFMPEG.Pusher.pas` — hardware acceleration probing and stream pushing.
- `docs/` — architecture notes, API references, platform notes, and the knowledge base used while porting.
- `EXT/` — optional **GPL-3.0-or-later** extension pack: Z core, raster and drawing closure, Pascal H.264/H.265 codecs, MiniAudio, and 16 demos (11 Lazarus/FPC + 5 Delphi) with screenshots. See `EXT/README.md`.
- `prebuilt/README.md`, `prebuilt/SHA256SUMS.txt`, `prebuilt/LICENSE.txt` — platform notes, checksums, and the GPL v3 text for the binary packages.

The ten `.7z` prebuilt packages are published on the [v9.0.2 Release page](https://github.com/PassByYou888/FFMPEG-9.0.2-ForPascal/releases/tag/v9.0.2). They are intentionally not stored in git history; no local build is required to use them.

---

## EXT extension pack

The root units stay a pure dynamic-import binding of FFmpeg 9.0.2. `EXT/` adds what is needed to go from import library to playable media applications and measurements:

- `EXT/lib/` — 383-file dependency closure (370 Pascal `.pas`/`.inc` units, 11 Win64 COFF `.obj` objects, 2 `.RES` bitmap-font resources): Z core and utilities, `Z.MemoryRaster` with PNG/JPEG/WEBP/JPEG-LS, the `Z.Agg.*` rasterizer, `Z.DrawEngine` LCL OpenGL / LCL Control / VCL / FMX faces, the `Z.FFMPEG.Player1/2/3` player stack dependencies, MiniAudio (13 units, backends for WASAPI/WinMM/CoreAudio/ALSA/AAudio), BASS API, `Z.h264.*` and `Z.h265.*` Pascal codecs.
- `EXT/demo/lazarus/` — 11 Lazarus / FPC 3.2.2 demos (`_176`–`_178` Player3+MiniAudio players, `_900`–`_907` codec/render/decode/seek/live labs) plus shared kit and `pmmake.pms`.
- `EXT/demo/delphi/` — 5 Delphi 13 (Win64) demos (`_900`–`_903`, `_904_SeekIndexFMX`).
- `EXT/demo/screenshots/` — 11 q50 JPEG screenshots; gallery at the end of this README.

`EXT/` is licensed GPL-3.0-or-later (see `EXT/LICENSE`, `EXT/THIRD_PARTY_NOTICES.md`, `EXT/LICENSES/`); the binding at the repository root remains LGPL-2.1-or-later. Build commands, demo descriptions and verification results are in `EXT/README.md` and `EXT/demo/README.md`; the export configuration is archived in `source-data/`.

---

## Prebuilt shared libraries

Each release archive expands to a platform directory that can be passed directly to `Load_ffmpeg`. All builds are FFmpeg 9.0.2 and expose the same seven libraries.

- `win64.7z` — Windows x86_64, official gyan.dev `full_build-shared` 9.0.2 (includes libx264, libx265, and other external codecs). Runtime-verified on Windows x64.
- `win32.7z` — Windows x86 (i686), built with zig cc / mingw32. Runtime-verified under WOW64.
- `winarm64.7z` — Windows AArch64. Structural verification only.
- `linux64.7z` — Linux x86_64, glibc 2.17 baseline. Runtime-verified on Debian 13.5.
- `linux-arm64.7z` — Linux AArch64. Structural verification only.
- `linux-loongarch64.7z` — Linux LoongArch64, glibc 2.36 baseline. Structural verification only.
- `freebsd-x64.7z` — FreeBSD 15 x86_64. Runtime-verified on FreeBSD 15.1.
- `macos-x64.7z` — macOS x86_64 (10.13+). Runtime-verified on macOS 10.13.6.
- `macos-arm64.7z` — macOS AArch64 (11.0+). Structural verification only.
- `android-arm64.7z` — Android AArch64 (API 21+), built with NDK r27c clang. Structural verification only.

Structural verification means architecture, SONAME/install name, export table, and the 228-symbol binding surface were checked on the build host; those targets were not executed on matching hardware. See `prebuilt/README.md` for build flags, origins, and the exact per-platform results.

---

## Loading the libraries

```pascal
uses Z.FFMPEG, Z.FFMPEG.Writer, Z.FFMPEG.Reader;

if not Load_ffmpeg('prebuilt\win64') then
  raise Exception.Create(FFmpeg_Load_Log);

WriteLn(av_version_info());   // e.g. 9.0.2-full_build-www.gyan.dev
```

`Load_ffmpeg(dir)` opens the seven libraries in dependency order. A partially deployed set still yields a usable binding, but `FFMPEGOK()` is true only when avutil, avcodec, and avformat are available. Missing optional symbols are recorded in `FFmpeg_Missing_Functions` instead of aborting the load.

---

## Building

The units target both Free Pascal 3.2.2 (Lazarus) and Delphi 13. The binding units carry `{$MODE DELPHI}` so they behave the same in either compiler. The binding units themselves depend only on the standard RTL. The media, player and player/writer units use the Z core units (`Z.Core`, `Z.PascalStrings`, `Z.MemoryRaster`, `Z.ZDB2.*`, and related files); those are bundled in `EXT/lib`, so add `EXT/lib` together with the repository root to the compiler unit path — no external checkout is needed.

Extension demos (16 projects; all unit paths are relative to this repository):

- **Lazarus / FPC 3.2.2** — from the repository root run `pmmake EXT\demo\lazarus\pmmake.pms --build --mode=Release`, or open any `.lpi` in Lazarus. Each project lists `..;..\Common;..\..\..\lib;..\..\..\..` as its unit search path and writes its executable to `EXT\demo\lazarus\Binary\`.
- **Delphi 13 / dcc64 Win64** — from each `EXT\demo\delphi\<project>` folder run `dcc64 -B -Q -M "-NSSystem;Xml;Data;Datasnap;Web;Soap;System.Win;Winapi;Vcl;FMX" "-U..\..\..\lib;..\..\..\.." "-I..\..\..\lib;..\..\..\.." "-NU..\Temp\dcu\<project>" "-E..\Binary" <project>.dpr`.

The original port was verified with FPC 3.2.2 and Delphi 13 Win64. The `docs/kb/` notes record the API surface, ABI versions, hardware-switch rules, and the known platform gaps. The EXT extension pass compiled 11/11 Lazarus projects (Release) and 5/5 Delphi projects; see `EXT/README.md` for the component list and `EXT/demo/README.md` for demo notes.

---

## Licence and third-party notices

The Pascal bindings, media units and documentation in this repository are written by Lao Zhang (PassByYou888) and released under **GNU Lesser General Public License v2.1 or later** (LGPL-2.1-or-later), matching FFmpeg's library licensing model. See the root `LICENSE`.

The optional `EXT/` extension directory is a separate **GPL-3.0-or-later** sub-project (`EXT/LICENSE`, `EXT/THIRD_PARTY_NOTICES.md`, `EXT/LICENSES/`). Its `EXT/lib` dependency closure includes the author's Z core/raster/drawing stack, the Z-H264 project (GPL-3.0-or-later, including Fev H.264 code), Z-H265 units derived in part from FFmpeg's HEVC implementation (LGPL-2.1-or-later, published in Z-H265), the MiniAudio Pascal port (originally MIT), and third-party components (AGG/AggPasMod, pascal_jls, CharLS-derived arithmetic, JsonDataObjects, mbed TLS Blowfish, IJG JPEG, libwebp-derived code, FastMD5/MD5_Transform-x64). These terms are compatible with GPLv3. The root binding stays LGPL-2.1-or-later and is not relicensed; a distributed combined work containing both parts falls under GPL-3.0-or-later.

This repository binds **FFmpeg 9.0.2** (Copyright (c) the FFmpeg developers), which is itself distributed under the LGPL/GPL depending on its build configuration. The binding layer does not relicense FFmpeg; the upstream FFmpeg copyright and licence notices apply to the FFmpeg libraries used at runtime.

The prebuilt binary packages under `prebuilt/` are **GPL v3** distributions built with `--enable-gpl` and statically linked with libx264; the official win64 full build also includes libx265. Each package retains the licence files shipped by its upstream build (see `prebuilt/LICENSE.txt`). **libx264** is GPL-2.0-or-later (or commercial from its authors); **libx265** is GPL-2.0 (or commercial from its authors). Because x265 is GPL-2.0 while the prebuilt bundle is labelled GPLv3, verify x265's GPLv2 compatibility and the upstream package terms before redistributing the binaries. The prebuilt packages may also carry additional components whose notices are listed in their package licence files.

No FFmpeg source tree is bundled here. The author grants no patent licence; H.264/AVC, H.265/HEVC, AAC and other codec standards may require separate patent-pool or owner licences depending on jurisdiction and use. This section is not legal advice.

---

## Dependencies

- This repository is a standalone project and declares no mandatory dependency on other repositories: the FFmpeg binding needs only the Pascal RTL, and the optional `EXT/` demos build against the dependency closure bundled in `EXT/lib` (sibling sources of that closure are the Z family repositories such as Z-H264, Z-H265 and Z-MediaKit). Toolchains, third-party components and runtime requirements are described in the sections above.

---

## Technology Systems

Classified by source files:

- FFmpeg & Media Playback (S15)
- H.264 Video Codec (S13)
- H.265 / HEVC Video Codec (S14)
- Audio Device & Codec Support (S16)
- Rendering & Graphics (S09)
- Core Library (S01)

---

## Code Statistics

- Code lines (non-empty, non-comment): 318,021
- Physical lines: 408,159
- Code files: 449
- Language breakdown: Pascal 318,021 (100.0%)
- Counting rules: code lines are non-empty, non-comment lines; binaries and form/project descriptor files are excluded. The count covers the 24 binding source files, the EXT library closure (370 counted `.pas`/`.inc` files; its 11 `.obj` objects and 2 `.res` fonts are binary) and the 16 demo projects (55 counted source files).

---

## Hypothetical AI Regeneration Cost Estimate

> Note: This repository was not necessarily written entirely by AI; much of the code may be human-written. The figures below are only a hypothetical budget for regenerating the entire codebase with AI from scratch, not actual expenses. Based on December 2026 API list prices (1 USD ≈ 7.1 CNY), assuming daytime work (no DeepSeek off-peak discount) and, based on statistical estimates, an average of 3 or more failed attempts per project; here we conservatively assume 3 failures (1 success + 3 failed retries = 4 attempts in total), with 5x source tokens for input and 2x for output per attempt, excluding caching and Batch discounts.
>
> No project is conjured out of thin air: every project is built through repeated failures, setbacks, and retries, which is the normal way an AI agent develops software. Before agents and the AI era became mainstream, the author also frequently overturned his own designs and architectures; each overturn was a step forward, and each overturn meant starting over from scratch. Traces of this evolution can be seen in projects such as ZServer4D and in the path from ZNet to ZNetV2.

- Source size: about 3,912,010 tokens (estimated at 3.34 characters/token)
- Estimated token consumption: about 78,240,200 input tokens, about 31,296,080 output tokens
- DeepSeek (deepseek-v4-pro daytime): about ¥1,549 ($218)
- Claude (Claude Sonnet 5.5/5.6): about ¥3,329 ($469)
- GPT (GPT-6.2 Sol): about ¥3,329 ($469)

---

## Demo screenshots

Representative screenshots of the 11 Lazarus demos (q50 JPEG, stored in `EXT/demo/screenshots/`; captured from the demo runs before collection).

`_176_ffmpeg_miniaudio_VideoPlayer` — Player3 + MiniAudio video playback with WASAPI audio clock:

![_176_ffmpeg_miniaudio_VideoPlayer](EXT/demo/screenshots/_176_ffmpeg_miniaudio_VideoPlayer.jpg)

`_177_ffmpeg_miniaudio_LiveStream` — Player3 + MiniAudio live stream player with reconnect:

![_177_ffmpeg_miniaudio_LiveStream](EXT/demo/screenshots/_177_ffmpeg_miniaudio_LiveStream.jpg)

`_178_ffmpeg_miniaudio_MoviePlayer` — Player3 + MiniAudio movie player with audio-master clock:

![_178_ffmpeg_miniaudio_MoviePlayer](EXT/demo/screenshots/_178_ffmpeg_miniaudio_MoviePlayer.jpg)

`_900_FFmpegVsPascalCodec` — six-lane comparison of libx264/libx265 and Z.H264/Z.H265 on 60 identical frames:

![_900_FFmpegVsPascalCodec](EXT/demo/screenshots/_900_FFmpegVsPascalCodec.jpg)

`_901_VclRenderEncodeLab` — five-lane render → encode → decode comparison with byte and PSNR scoring:

![_901_VclRenderEncodeLab](EXT/demo/screenshots/_901_VclRenderEncodeLab.jpg)

`_902_DecodePlaybackLab` — decoded-frame playback with split, blink, diff and PSNR views:

![_902_DecodePlaybackLab](EXT/demo/screenshots/_902_DecodePlaybackLab.jpg)

`_903_SeekIndexLab` — keyframe-index random access certification (300 of 300 seeks landed on their own frame):

![_903_SeekIndexLab](EXT/demo/screenshots/_903_SeekIndexLab.jpg)

`_904_SeekDirectLab` — direct-seek certification rendered by the adaptive single page:

![_904_SeekDirectLab](EXT/demo/screenshots/_904_SeekDirectLab.jpg)

`_905_LivePushLab` — RTMP live push of a generated H.264 test picture:

![_905_LivePushLab](EXT/demo/screenshots/_905_LivePushLab.jpg)

`_906_LivePullLab` — RTMP live pull with measured fps, decode time and reconnect count:

![_906_LivePullLab](EXT/demo/screenshots/_906_LivePullLab.jpg)

`_907_LivePullGL` — live pull presented as an OpenGL texture by the Z draw engine:

![_907_LivePullGL](EXT/demo/screenshots/_907_LivePullGL.jpg)

---

## 授权与法律风险自评清单

> 本清单为工程自评，不构成法律意见，也不构成权利无瑕疵担保；使用或分发前请阅读根 `LICENSE`、`THIRD_PARTY_NOTICES.md` 与 `LICENSES/`。

- **根许可**：LGPL-2.1（见根目录 `LICENSE`）；动态链接与静态链接义务不同，第三方组件保留其原许可。
- **源码再分发**：保留根 `LICENSE`、版权声明、源文件头归属与第三方许可提示；修改第三方文件须保留原声明并注明修改。
- **二进制与模型分发**：随包附带本仓库的许可与第三方声明；若 Release 附件包含第三方库/模型，按上游要求附带其许可全文与归属。
- **商业/闭源分发**：LGPL 允许在满足链接、源码提供与可替换性义务的前提下与专有程序组合；静态链接或修改库本身前须逐项核对义务。
- **专利与标准**：如涉及编解码、算法、模型或行业标准，仓库许可不授予专利许可，商业分发前自行做 FTO/专利评估。
- **无担保**：软件按“现状”提供，不附带适销性、特定用途适用性或不侵权担保，使用风险自担。
- **结论**：如不能接受上述任一残余风险，请先替换相关组件、取得授权或停止使用/分发。

## About the author

**Lao Zhang (QQ: 600585)** — independent developer (PassByYou888), maintaining the Z-family open-source projects. Projects and feedback: <https://github.com/PassByYou888>.
