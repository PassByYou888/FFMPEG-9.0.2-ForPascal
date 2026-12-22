# EXT — extension pack for FFMPEG-9.0.2-ForPascal

`EXT\` is an optional extension directory for this repository. It keeps the
root **FFmpeg 9.0.2 Pascal binding** as a pure import library and adds, next to
it:

- the **player / renderer stack** (`Z.FFMPEG.Player1/2/3`, Z draw-engine LCL
  OpenGL / VCL / FMX interfaces, BASS API);
- the **Z core, raster and drawing libraries** (`Z.Core`, `Z.PascalStrings`,
  `Z.MemoryRaster`, `Z.Agg.*`, `Z.DrawEngine.*`, `Z.h264.*`, `Z.h265.*`, …);
- the **audio output layer** (MiniAudio Pascal port, WASAPI / CoreAudio /
  ALSA / AAudio / WinMM);
- **16 ready-to-build demos** collected from the author's S-drive (Delphi) and
  Q-drive (Lazarus/FPC) demo folders, together with screenshots.

## License of EXT

`EXT\` is an independent sub-project distributed under **GPL-3.0-or-later**.
The root FFmpeg 9.0.2 Pascal binding stays **LGPL-2.1-or-later** and is not
relicensed. The EXT demos compile against the root binding units, so a
distributed combined work falls under GPL-3.0-or-later while the binding keeps
its LGPL-2.1-or-later terms for standalone use.

See:

- [`EXT\LICENSE`](LICENSE) — GPL-3.0-or-later full text and scope header;
- [`EXT\THIRD_PARTY_NOTICES.md`](THIRD_PARTY_NOTICES.md) — file-level
  attribution, copyright and compatibility notes;
- [`EXT\LICENSES\`](LICENSES/) — upstream license texts.

## Contents

- **`lib\`** — dependency closure that makes the demos build from this
  repository alone: **383 files** (370 `.pas` / `.inc` units, 11 Win64 COFF
  `.obj` objects, 2 `.RES` bitmap-font resources).
- **`demo\lazarus\`** — 11 Lazarus / FPC 3.2.2 projects (`_176`–`_178`,
  `_900`–`_907`), the shared page kit in `Common\`, and `pmmake.pms`.
- **`demo\delphi\`** — 5 Delphi 13 (Win64) projects (`_900`–`_903`,
  `_904_SeekIndexFMX`).
- **`demo\screenshots\`** — 11 q50 JPEG screenshots (one per Lazarus demo).
- **`demo\README.md`** — demo list, build commands and runtime notes.

### `EXT\lib` composition

- **Z core & utilities** — `Z.Core`, `Z.PascalStrings`, `Z.Status`, `Z.Json`,
  `Z.ZDB2`, `Z.ZDB.*`, `Z.ObjectData`, `Z.MemoryStream`, `Z.Compress`,
  `Z.LZ4_Pas`, `Z.Snappy_Pas`, `Z.AES`, `Z.Cipher*`, `Z.MD5` (+ objects),
  `Z.DFE`, `Z.Expression`, `Z.Geometry*` and related units.
- **Raster & drawing** — `Z.MemoryRaster` (PNG / JPEG / WEBP / JPEG-LS via
  `Z.JLS.*`), AGG rasterizer (`Z.Agg.*`, 158 files), `Z.DrawEngine` with
  LCL OpenGL, LCL Control, VCL and FMX faces, bitmap font resources.
- **Codecs** — `Z.h264.*` (20 units + 6 `x64` objects) and `Z.h265.*`
  (12 units/includes + 3 `x64` objects), Pascal H.264 / H.265 encoders and
  decoders used by the comparison and playback labs.
- **Audio** — `Z.MiniAudio.*` (13 units: device layer, converters, ring
  buffer, platform backends) and `Z.Sound.Bass.API`.

The closure is computed from the `uses` graph of the root binding units and the
demos, then resolved through `{$I}` / `$L` directives. Audio codecs not
referenced by the closure (AAC / FLAC / MP3 / Opus) are intentionally absent.

### How `EXT\lib` was produced

1. The dependency closure was enumerated from the Z mother libraries and
   exported with the internal CodeBuilder tool; include directives were
   rewritten to relative `{$I Z.Define.inc}`.
2. Files were reconciled with the compliance-reviewed snapshot published in
   `Z-MediaKit\dep`: 381 of the 383 exported files were replaced by their
   reviewed counterparts; the remaining 2 (`Z.DrawEngine.VCL.pas`,
   `Z.DrawEngine.LCL.Control.pas`) are the CodeBuilder export.
3. Internal absolute paths were removed from comments of exported units and
   demo sources (cosmetic only).
4. `Z.AES.pas` received a small Delphi-compatibility adjustment: it now emits
   `{$POINTERMATH ON}` and uses `TAESBuffer` for the 16-byte block helpers
   instead of open-array `array of Byte` parameters. The AES algorithm and the
   public API are unchanged; the unit compiles under FPC 3.2.2 and Delphi 13.

The export configuration is archived in
[`source-data/codebuilder/FFMPEG-EXT.code_cfg`](../source-data/codebuilder/FFMPEG-EXT.code_cfg)
with drive/path placeholders (see [`source-data/README.md`](../source-data/README.md)).
No Pascal unit rename was performed for EXT, so no Pascal Unit Rewrite job is
recorded.

## Building the EXT demos

Unit search paths are relative, so the repository can be copied anywhere.

- **Lazarus / FPC 3.2.2** (from the repository root):

  ```
  pmmake EXT\demo\lazarus\pmmake.pms --build --mode=Release
  ```

  Output: `EXT\demo\lazarus\Binary\*.exe`; intermediate files:
  `EXT\demo\lazarus\Temp\`. Every `.lpi` lists
  `..;..\Common;..\..\..\lib;..\..\..\..` as its unit path.

- **Delphi 13 / dcc64 (Win64)**, from each `EXT\demo\delphi\<project>` folder:

  ```
  dcc64 -B -Q -M "-NSSystem;Xml;Data;Datasnap;Web;Soap;System.Win;Winapi;Vcl;FMX" ^
        "-U..\..\..\lib;..\..\..\.." "-I..\..\..\lib;..\..\..\.." ^
        "-NU..\Temp\dcu\<project>" "-E..\Binary" <project>.dpr
  ```

To use `EXT\lib` in your own project, add `EXT\lib` and the repository root to
the compiler unit path together with the Z core units.

## Verification

- **FPC 3.2.2 / Lazarus**: 11 of 11 Lazarus projects compile in Release mode
  (`pmmake EXT\demo\lazarus\pmmake.pms --build`).
- **Delphi 13 (dcc64, Win64)**: 5 of 5 Delphi projects compile with the
  command line above.
- The build gate covers compilation. The screenshots in
  `EXT\demo\screenshots\` were captured from the original demo runs before the
  demos were collected into this folder.

## Modification and maintenance notes

- Modified files inherited from upstream/author projects keep their original
  copyright headers; the changes are limited to include path normalization,
  privacy redaction of comments and the `Z.AES.pas` Delphi-compatibility edit
  described in `THIRD_PARTY_NOTICES.md`.
- Do not upgrade a single unit inside `EXT\lib` in isolation: recompute the
  closure and re-check `THIRD_PARTY_NOTICES.md` and `LICENSES\` when any unit
  is added or replaced.
- This EXT extension was assembled on 2026-12-23.