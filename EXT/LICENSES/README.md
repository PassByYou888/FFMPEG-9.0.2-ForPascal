# LICENSES — third-party license texts and index

This folder stores the license texts for the non-author-original parts of the
`EXT\` extension directory of `FFMPEG-9.0.2-ForPascal`. The top-level
[`EXT\LICENSE`](../LICENSE) is the GPL-3.0-or-later license of `EXT\` as a
whole; the files here do not change any upstream license. File-level
attribution, derivation and compatibility notes are in
[`EXT\THIRD_PARTY_NOTICES.md`](../THIRD_PARTY_NOTICES.md).

- **`LGPL-2.1.txt`** — FFmpeg HEVC tables and reference-derived parts
  (`EXT\lib\Z.h265.*`, LGPL-2.1-or-later)
- **`LGPL-3.0.txt`** — MD5 x64 assembly (`Z.MD5_64.obj`; MPL-2.0 or
  LGPL-3.0-or-later dual-licensed, used here under LGPL-3.0-or-later)
- **`Apache-2.0.txt`** — mbed TLS Blowfish port (`Z.Cipher.imp_TBlowfish.inc`,
  Apache-2.0)
- **`BSD-3-Clause-libwebp.txt`** — libwebp reference-derived parts
  (`Z.MemoryRaster.WEBP.*`, BSD-3-Clause)
- **`BSD-3-Clause-CharLS.txt`** — JPEG-LS arithmetic-coding cache logic
  reference (CharLS, BSD-3-Clause)
- **`MIT.txt`** — pascal_jls (`Z.JLS.*`, MIT) and JsonDataObjects
  (`Z.Delphi.JsonDataObjects.pas`, MIT)
- **`MIT-Z-audio-family.txt`** — the author's audio-family MIT license
  (MiniAudioPortPascal, Copyright (c) 2026 Lao Zhang)
- **`IJG.txt`** — Independent JPEG Group JPEG code (`Z.MemoryRaster.JPEG.*`,
  IJG License)
- **`AGG-2.4.txt`** — Anti-Grain Geometry 2.4 / AggPasMod (`Z.Agg.*`,
  AGG 2.4 Public License)
- **`miniaudio-upstream.txt`** — miniaudio 0.11.26 upstream Unlicense / MIT-0
  dual-license statement

If a dependency is added or replaced in the future, update this folder and
`EXT\THIRD_PARTY_NOTICES.md` together.