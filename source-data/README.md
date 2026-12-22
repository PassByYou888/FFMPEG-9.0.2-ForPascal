# source-data — export configuration for EXT

This folder is not part of the runtime library. It records how the `EXT\lib`
dependency closure was exported from the Z mother libraries so the export can
be audited and replayed.

## Files

- **`codebuilder/FFMPEG-EXT.code_cfg`** — CodeBuilder export configuration
  (11 rules producing the `lib\` closure: Z core units, raster/drawing/AGG
  units, MiniAudio units, LCL OpenGL / VCL / FMX / LCL Control drawing
  interfaces, BASS API, Z.H264, Z.H265 and ObjectData/ZDB units; options:
  `Header_Mode=auto`, `Line_Ending=crlf`, `Include_Name=Z.Define.inc`,
  `Rewrite_Filter=*.pas;*.dpr;*.dpk;*.pp;*.lpr;*.inc`, `Ensure_Include=True`,
  `Include_Path_Relative=True`).

## Placeholders instead of absolute paths

`FFMPEG-EXT.code_cfg` stores placeholders instead of native absolute paths:

- `<MOTHER_DRIVE>\...` — the drive that held the Z mother libraries at export
  time;
- `<BUILD_OUT>` — the staging output folder that received the exported `lib\`.

Every rule (directory, filter list, destination) is otherwise unchanged and
can be checked item by item.

## How to replay on another machine

1. Replace `<MOTHER_DRIVE>` and `<BUILD_OUT>` in the configuration with paths
   that exist on the new machine.
2. Run `SourceCodeBuilderTool.exe --config <cfg> --check-config`, then
   `SourceCodeBuilderTool.exe <cfg> <out_dir> --dry-run`, then
   `SourceCodeBuilderTool.exe <cfg> <out_dir> --log <build.log>` and confirm
   `directives bad=0` and `RESULT: SUCCESS` (383 files selected).
3. Reconcile the exported files with the compliance-reviewed `Z-MediaKit\dep`
   snapshot by file name (381 files in this export), see
   `EXT\THIRD_PARTY_NOTICES.md`.
4. No Pascal Unit Rewrite job was needed for EXT: the demo and library unit
   names were kept unchanged, so this folder contains no
   `pascal-unit-rewriter\` data.

## Related documents

- `EXT\README.md` — EXT layout, composition and verification.
- `EXT\THIRD_PARTY_NOTICES.md` — attribution and license of every component in
  `EXT\lib`.