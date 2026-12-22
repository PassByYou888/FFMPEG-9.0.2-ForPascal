# FFmpeg 9.0.2 for Pascal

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
- `prebuilt/README.md`, `prebuilt/SHA256SUMS.txt`, `prebuilt/LICENSE.txt` — platform notes, checksums, and the GPL v3 text for the binary packages.

The ten `.7z` prebuilt packages are published on the [v9.0.2 Release page](https://github.com/PassByYou888/FFMPEG-9.0.2-ForPascal/releases/tag/v9.0.2). They are intentionally not stored in git history; no local build is required to use them.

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

The units target both Free Pascal 3.2.2 (Lazarus) and Delphi 13. The binding units carry `{$MODE DELPHI}` so they behave the same in either compiler. They depend on the Z core units (`Z.Core`, `Z.PascalStrings`, `Z.MemoryRaster`, `Z.ZDB2.*`, and related files); keep those units on the compiler unit path.

The original port was verified with FPC 3.2.2 and Delphi 13 Win64. The `docs/kb/` notes record the API surface, ABI versions, hardware-switch rules, and the known platform gaps.

---

## Licence and third-party notices

The Pascal bindings, media units and documentation in this repository are written by Lao Zhang (PassByYou888) and released under **GNU Lesser General Public License v2.1 or later** (LGPL-2.1-or-later), matching FFmpeg's library licensing model. See the root `LICENSE`.

This repository binds **FFmpeg 9.0.2** (Copyright (c) the FFmpeg developers), which is itself distributed under the LGPL/GPL depending on its build configuration. The binding layer does not relicense FFmpeg; the upstream FFmpeg copyright and licence notices apply to the FFmpeg libraries used at runtime.

The prebuilt binary packages under `prebuilt/` are **GPL v3** distributions built with `--enable-gpl` and statically linked with libx264; the official win64 full build also includes libx265. Each package retains the licence files shipped by its upstream build (see `prebuilt/LICENSE.txt`). **libx264** is GPL-2.0-or-later (or commercial from its authors); **libx265** is GPL-2.0 (or commercial from its authors). Because x265 is GPL-2.0 while the prebuilt bundle is labelled GPLv3, verify x265's GPLv2 compatibility and the upstream package terms before redistributing the binaries. The prebuilt packages may also carry additional components whose notices are listed in their package licence files.

No FFmpeg source tree is bundled here. The author grants no patent licence; H.264/AVC, H.265/HEVC, AAC and other codec standards may require separate patent-pool or owner licences depending on jurisdiction and use. This section is not legal advice.

---

## Dependencies

- This repository is a standalone project and declares no mandatory dependency on other repositories in the family; toolchains, third-party components, models and other build/runtime requirements are described in the corresponding sections above.

---

## Technology Systems

Classified by source files:

- FFmpeg & Media Playback (S15)

---

## Code Statistics

- Code lines (non-empty, non-comment): 17,408
- Physical lines: 21,723
- Code files: 24
- Language breakdown: Pascal 17,408 (100.0%)
- Counting rules: code lines are non-empty, non-comment lines; binaries and form/project descriptor files are excluded.

---

## Hypothetical AI Regeneration Cost Estimate

> Note: This repository was not necessarily written entirely by AI; much of the code may be human-written. The figures below are only a hypothetical budget for regenerating the entire codebase with AI from scratch, not actual expenses. Based on December 2026 API list prices (1 USD ≈ 7.1 CNY), assuming daytime work (no DeepSeek off-peak discount) and, based on statistical estimates, an average of 3 or more failed attempts per project; here we conservatively assume 3 failures (1 success + 3 failed retries = 4 attempts in total), with 5x source tokens for input and 2x for output per attempt, excluding caching and Batch discounts.
>
> No project is conjured out of thin air: every project is built through repeated failures, setbacks, and retries, which is the normal way an AI agent develops software. Before agents and the AI era became mainstream, the author also frequently overturned his own designs and architectures; each overturn was a step forward, and each overturn meant starting over from scratch. Traces of this evolution can be seen in projects such as ZServer4D and in the path from ZNet to ZNetV2.

- Source size: about 233,853 tokens (estimated at 3.34 characters/token)
- Estimated token consumption: about 4,677,060 input tokens, about 1,870,824 output tokens
- DeepSeek (deepseek-v4-pro daytime): about ¥92.61 ($13.04)
- Claude (Claude Sonnet 5.5/5.6): about ¥199 ($28.06)
- GPT (GPT-6.2 Sol): about ¥199 ($28.06)

---

## About the author

**Lao Zhang (QQ: 600585)** — independent developer (PassByYou888), maintaining the Z-family open-source projects. Projects and feedback: <https://github.com/PassByYou888>.
