# THIRD_PARTY_NOTICES — third-party origins, copyright and licenses (EXT)

This document covers the `EXT\` extension directory of the repository
`FFMPEG-9.0.2-ForPascal` (GitHub: `PassByYou888/FFMPEG-9.0.2-ForPascal`).
It lists the code, tables, ports and resources in `EXT\` that are not entirely
original work of the author (Lao Zhang / PassByYou888), together with their
copyright and license. Together with [`LICENSE`](LICENSE) and
[`LICENSES/`](LICENSES/) it forms the third-party compliance material of `EXT\`.
**This document is not legal advice.**

## 0. Summary

- `EXT\` is an independent sub-project distributed under **GPL-3.0-or-later**;
  [`EXT\LICENSE`](LICENSE) is the full GPLv3 text.
- The FFmpeg 9.0.2 Pascal binding units at the repository root
  (`Z.FFMPEG.*.pas` / `Z.FFMPEG.*.inc`) keep their own license,
  **LGPL-2.1-or-later** (root `LICENSE`). `EXT\lib` does not duplicate them;
  the EXT demos compile against the root units directly.
  LGPL-2.1-or-later is compatible with GPLv3 in one direction: a combined work
  containing both parts may be distributed under GPL-3.0-or-later, while the
  binding remains LGPL-2.1-or-later for standalone use.
- All third-party components identified below (LGPL-2.1-or-later, LGPL-3.0-or-later,
  MIT, BSD-3-Clause, Apache-2.0, IJG, AGG 2.4 Public License,
  Unlicense/MIT-0) are compatible with GPL-3.0-or-later; license texts are in
  [`LICENSES/`](LICENSES/).
- `EXT\lib` is the dependency closure required to compile the EXT demos:
  **383 files** = 370 `.pas` / `.inc` source files + 11 Win64 COFF `.obj`
  objects + 2 `.RES` bitmap-font resources. The author-written units in it are
  the Z core / raster / drawing / audio-integration layers; it also contains
  the same-author codec projects Z-H264 and Z-H265 and several third-party
  components. **`EXT\lib` is not all author-original.**
- `EXT\` contains **no FFmpeg binary and no native FFmpeg source code**. FFmpeg
  9.0.2 shared libraries are downloaded separately from the GitHub Releases of
  this repository.
- `Z.AES.pas` in `EXT\lib` is the clean-room implementation (FIPS-197).
  `Z.Int128.pas` still carries its historical origin note; see section 1.6 and
  section 2 for the remaining risk.

## 1. Attribution and license by component

### 1.1 EXT extension layer (`EXT\demo`, `EXT\README.md`, `EXT\THIRD_PARTY_NOTICES.md`, `source-data\`)

- **Files**: the demo projects under `EXT\demo\lazarus` and `EXT\demo\delphi`
  (plus `EXT\demo\lazarus\pmmake.pms`), the demo screenshots, the EXT
  documentation, and the export configuration in `source-data\`.
- **Copyright**: Copyright (C) 2026 老张 (PassByYou888).
- **License**: GPL-3.0-or-later.
- **Notes**: the demos are demonstration programs for the root FFmpeg binding
  and the `EXT\lib` Z stack. Their UI text and logic were written by the author.

### 1.2 Z-H264 shared units (`EXT\lib\Z.h264.*`)

- **Files**: 20 Pascal units / include files (`Z.h264.*.pas`, `Z.h264.Platform.inc`)
  and 6 Win64 COFF objects (`h264_simd_x64.obj`, `pixel_4x4_x64.obj`,
  `intra_pred_x64.obj`, `motion_comp_x64.obj`, `pixel_x64.obj`, `frame_x64.obj`).
- **Origin**: the `Z-H264` project (<https://github.com/PassByYou888/Z-H264>),
  GPL-3.0-or-later; its historical origin includes H.264 code by David Pethes
  (Fev), GPLv3-or-later, and Z framework adaptation by the author.
- **License**: GPL-3.0-or-later. Original copyright and license headers are kept.
- **Notes**: the `EXT\lib` copy only normalizes include directives to
  `{$I Z.Define.inc}` and removes internal absolute paths from comments.

### 1.3 Z-H265 shared units (`EXT\lib\Z.h265.*`)

- **Files**: 12 Pascal units / include files (`Z.h265.*.pas`,
  `Z.h265.CabacDec.Data.inc`, `Z.h265.Tables.Data.inc`, `Z.h265.Tables.Idct.inc`)
  and 3 Win64 COFF objects (`h265_deblock_x64.obj`, `h265_simd_x64.obj`,
  `h265_xform_avx2.obj`).
- **Upstream copyright**: FFmpeg `libavcodec/hevc_cabac.c` header declares
  `Copyright (c) 2012-2013 Guillaume Martres` and
  `Copyright (c) 2012-2013 Gildas Cocherel`; the FFmpeg project and its
  contributors retain other copyrights.
- **Upstream license**: FFmpeg main tree is LGPL-2.1-or-later
  ([`LICENSES/LGPL-2.1.txt`](LICENSES/LGPL-2.1.txt)); the code is also
  published through the `Z-H265` project
  (<https://github.com/PassByYou888/Z-H265>, GPL-3.0-or-later).
- **License in EXT**: GPL-3.0-or-later.

### 1.4 MiniAudio Pascal port (`EXT\lib\Z.MiniAudio.*`)

- **Files**: 13 units — `Types`, `Device`, `DeviceIntf`, `Convert`,
  `ChannelConverter`, `RingBuffer`, `Utils` and the AAudio / ALSA / CoreAudio /
  Null / WASAPI / WinMM backends.
- **Origin**: a pure Pascal rewrite/port of
  [mackron/miniaudio](https://github.com/mackron/miniaudio) 0.11.26, made by
  the author and published separately as MiniAudioPortPascal under MIT.
- **Upstream license**: miniaudio is dual-licensed Unlicense / MIT-0
  ([`LICENSES/miniaudio-upstream.txt`](LICENSES/miniaudio-upstream.txt)).
- **Notes**: the dependency closure of the EXT demos only references these 13
  units; the codec bridge units of the audio family (MP3 / AAC / Flac / Opus /
  PcmSource) are not part of `EXT\lib`. The MIT terms of MiniAudioPortPascal
  ([`LICENSES/MIT-Z-audio-family.txt`](LICENSES/MIT-Z-audio-family.txt)) stay
  valid for the ported part inside this GPL-3.0-or-later combined work.

### 1.5 Z base library and raster library closure (`EXT\lib\Z.*`)

- **AGG / AggPasMod**: `EXT\lib\Z.Agg.*` (158 units / include files).
  Copyright (C) 2002-2005 Maxim Shemanarev; Pascal port Copyright (c) 2005-2006
  Milan Marusinec; AggPasMod fork Copyright (c) 2012-2017 Christian-W. Budde.
  Anti-Grain Geometry 2.4 Public License,
  [`LICENSES/AGG-2.4.txt`](LICENSES/AGG-2.4.txt). Original headers are kept.
- **pascal_jls**: `EXT\lib\Z.JLS.*` (9 units) and the JPEG-LS path in
  `Z.MemoryRaster.pas`. Copyright (c) 2018 zekiguven
  (<https://github.com/zekiguven/pascal_jls>), MIT,
  [`LICENSES/MIT.txt`](LICENSES/MIT.txt).
- **CharLS reference**: arithmetic-coding cache logic referenced by
  `Z.JLS.BitIO.pas` and related JPEG-LS units
  (<https://github.com/team-charls/charls>, BSD-3-Clause, Copyright (c) 2007,
  Jan de Vaan and Victor Derks),
  [`LICENSES/BSD-3-Clause-CharLS.txt`](LICENSES/BSD-3-Clause-CharLS.txt).
- **JsonDataObjects**: `EXT\lib\Z.Delphi.JsonDataObjects.pas`. Copyright (c)
  2015-2016 Andreas Hausladen, MIT,
  [`LICENSES/MIT.txt`](LICENSES/MIT.txt).
- **mbed TLS Blowfish**: `EXT\lib\Z.Cipher.imp_TBlowfish.inc`. The F function
  is ported verbatim from mbed TLS (ARM Limited), Apache-2.0,
  [`LICENSES/Apache-2.0.txt`](LICENSES/Apache-2.0.txt); the attribution and
  license note is kept in the file header.
- **Independent JPEG Group (IJG)**: `EXT\lib\Z.MemoryRaster.JPEG.*` units.
  Copyright (C) 1991-1998, Thomas G. Lane; Pascal translation/adaptation
  records Nils Haeck (SIMDesign). IJG License,
  [`LICENSES/IJG.txt`](LICENSES/IJG.txt).
- **libwebp reference-derived code**: `EXT\lib\Z.MemoryRaster.WEBP.pas` and
  `Z.MemoryRaster.WEBP.*.inc`. Copyright (c) 2010, Google Inc. All rights
  reserved. BSD-3-Clause,
  [`LICENSES/BSD-3-Clause-libwebp.txt`](LICENSES/BSD-3-Clause-libwebp.txt).
  The Google name may not be used to endorse derived products.
- **FastMD5 / MD5_Transform-x64**: `EXT\lib\Z.MD5.pas`,
  `EXT\lib\Z.MD5_32.obj`, `EXT\lib\Z.MD5_64.obj`. 32-bit algorithm by Peter
  Sawatzki; 64-bit and Rtlabs version Copyright (C) 2018-2020 Ritlabs, SRL;
  Copyright (C) 2020-2025 Maxim Masiutin. MD5_Transform-x64 is MPL-2.0 or
  LGPL-3.0-or-later dual-licensed; used here under LGPL-3.0-or-later,
  [`LICENSES/LGPL-3.0.txt`](LICENSES/LGPL-3.0.txt). File headers keep the
  attribution.
- **Author-written Z base units**: the remaining `EXT\lib\Z.*.pas` / `.inc`
  files (`Z.Core`, `Z.PascalStrings`, `Z.Status`, `Z.Json`, `Z.ZDB2`,
  `Z.ZDB*`, `Z.ObjectData`, `Z.MemoryStream`, `Z.MemoryRaster`,
  `Z.DrawEngine`, `Z.DrawEngine.FMX/VCL/LCL.*`, `Z.Cipher`, `Z.Compress`,
  `Z.LZ4_Pas`, `Z.Snappy_Pas`, `Z.Sound.Bass.API`, `Z.MediaCenter`,
  `Z.Geometry*`, etc.) were written by Lao Zhang (PassByYou888) and are
  distributed under GPL-3.0-or-later with `EXT\`.

### 1.6 AES / Int128 status

- `EXT\lib\Z.AES.pas` is the clean-room AES-128/192/256 implementation
  (FIPS-197) from the Z-H265 compliance rework; its header states that no
  third-party AES code is used.
- **Local modification (2026-12-23)**: for Delphi compatibility the unit adds
  `{$POINTERMATH ON}` and replaces open-array `array of Byte` parameters and
  local buffers with the existing `TAESBuffer` type (same 16-byte layout; no
  algorithm or API change). Verified with FPC 3.2.2 (Lazarus) and Delphi 13
  (dcc64 Win64) builds of the demos.
- `EXT\lib\Z.Int128.pas` still has a file header referring to
  `eStreamSoftware/delphi-int128`, whose upstream provides no LICENSE file.
  Its origin remains a residual risk; it is not claimed to be a cleared
  clean-room version.
- Both units are distributed with `EXT\` under GPL-3.0-or-later.

### 1.7 Built-in bitmap font resources

- **Files**: `EXT\lib\Z.MemoryRaster.Font.inc`,
  `EXT\lib\Z.MemoryRaster.Font.Data.inc`,
  `EXT\lib\MemoryRaster_DefaultFont.RES`,
  `EXT\lib\MemoryRaster_LargeFont.RES`.
- **Status**: generated bitmap font caches from the author's internal font
  build tool; the original font name and license are not recorded. Replace
  them with a clearly licensed open font before a commercial release that
  redistributes the resources, or document the font license.

## 2. Remaining boundaries and notes

1. **Z.Cipher candidate ciphers**: `EXT\lib\Z.Cipher.imp_TSerpent.inc` notes
   that S-box / data paths follow the Anderson-Biham-Knudsen Serpent reference
   implementation without a separate license statement in the file;
   `Z.Cipher.imp_TBlowfish.inc` is attributed to mbed TLS (Apache-2.0).
   Confirm with upstream or rewrite before a commercial release.
2. **H.265 wording**: `EXT\lib\Z.h265.*` mentions x265 only for bitstream
   conformance/testing comparison. No x265 code is included; if any x265
   derived code is introduced later, re-evaluate GPLv2-only compatibility.
3. **Standard patents**: H.264/AVC, H.265/HEVC, AAC, MP3 and other codec
   standards are covered by independent patent pools/owners. GPL/LGPL cover
   copyright only and grant no patent license. This repository provides no
   patent grant or FTO analysis; consult a patent professional for commercial
   use.
4. **Modifications made for this EXT export**:
   - include directives in exported units normalized to relative
     `{$I Z.Define.inc}`;
   - internal absolute paths removed from comments in
     `Z.h265.Encoder.pas`, `Z.JLS.Global.pas`, `Z.MemoryRaster.Font.inc` and
     the demo sources (cosmetic only; no code semantics changed);
   - `Z.AES.pas` Delphi-compatibility edits described in section 1.6.
5. **Same-author projects with different licenses**: Z-H264 / Z-H265 are
   GPL-3.0-or-later; MiniAudioPortPascal is MIT. In `EXT\` they appear as
   part of a GPL-3.0-or-later combined work; their original terms remain
   valid for the corresponding portions. GPLv3 allows combining MIT /
   BSD-3-Clause / Apache-2.0 code.

## 3. Maintenance rules

- When adding third-party code, tables or resources to `EXT\`, update this
  file and `EXT\LICENSES\` at the same time and keep original copyright and
  license headers in the source files.
- Do not paste code of unknown origin or with incompatible licenses (in
  particular GPLv2-only code) into `EXT\`.
- `EXT\lib` is a dependency closure snapshot; upgrading any unit requires
  re-computing the closure and reviewing this document again.
- This document was last updated: 2026-12-23.