# 85 - ABI record layout audit across all ten prebuilt targets (2026-12-18)

> Full detailed tables (all 32 records' `sizeof`/alignment and all 491 field
> offsets for W32 / W64 / LP64) are in `kb/86-abi-struct-layout-details-20261218.md`.

Question: do the record layouts in `Z.FFMPEG.Structs.inc` match the C ABI of
every target shipped in `<core-lib>\ffmpeg\prebuilt\`, including platform-dependent
field sizes and alignment? Answer: **yes, 32 records / 491 fields per target,
0 offset or sizeof mismatches on all ten targets**, with one platform-dependent
field (`AVIOContext.checksum`) explicitly modeled by the binding.

## What was compared

Pascal side: all records of the FFmpeg ABI mirrored by the binding:
31 records in `Z.FFMPEG.Structs.inc` plus `TAVRational` from `Z.FFMPEG.pas`
= **32 records, 491 fields** (including nested records and arrays). Opaque
`record end` forward types (`TAVBuffer`, `TAVFilterContext`, ...) have no
layout by design and were excluded. Other records in the library units
(`TFFMPEG_*`, `TBASS_*`, `TRaster_Frag`, ...) are internal Pascal structures,
not FFmpeg ABI.

C side: the FFmpeg **9.0.2 public headers** (`<core-lib>\ffmpeg\downloads\headers`,
143 of 145 files byte-identical to `downloads\src\FFmpeg-n9.0.2`; the two
generated files absent from the source tree are `libavutil/avconfig.h` and
`libavutil/ffversion.h`). Layouts were dumped by clang's
`-Xclang -fdump-record-layouts` separately for every target:

* `zig cc 0.17.0` for win64 (`x86_64-windows-gnu`), win32 (`x86-windows-gnu`),
  winarm64 (`aarch64-windows-gnu`), linux64 (`x86_64-linux-gnu`),
  linux-arm64 (`aarch64-linux-gnu`), linux-loongarch64
  (`loongarch64-linux-gnu`), freebsd-x64 (`x86_64-freebsd`), macos-x64
  (`x86_64-macos.10.13`), macos-arm64 (`aarch64-macos.11.0`);
* Android NDK r27c clang for android-arm64 (`aarch64-linux-android21` with
  the NDK sysroot).

Then, for every target, every Pascal field was compared against the C dump:
field name mapping (`type_`->`type`, `unit_`->`unit`, `end_`->`end`,
`next_`->`next`, `opt_type`->`type`), field order, byte offset, record
`sizeof` and record alignment.

## Result

* All 10 targets: **32 records, 491 fields, 0 field-offset mismatches,
  0 sizeof/align mismatches**. No record is prefix-only: every record ends at
  the same field as the C struct (including `AVCodecContext`, `AVFormatContext`,
  `AVIOContext`, `AVStream`, `AVCodec`, `AVInputFormat`, `AVOutputFormat`,
  `AVHWDeviceContext`, `AVHWFramesContext`, `AVCodecHWConfig`).
* ABI rules verified: 64-bit targets have 8-byte pointers and 8-byte alignment
  for Int64/Double; win32 has 4-byte pointers (`AVFrame` 296 vs 424,
  `AVCodecContext` 744 vs 864, `AVFormatContext` 368 vs 480, `AVStream` 184 vs
  216, `AVPacket` 80 vs 104); enums are 4 bytes everywhere.
* The only C type whose size differs between Windows and the other 64-bit
  targets is `unsigned long` in `AVIOContext.checksum` (`long` is 4 bytes on
  Windows LLP64, 8 bytes on LP64 Linux/macOS/FreeBSD/Android). The binding
  already models it:

  ```pascal
  {$IFDEF MSWINDOWS}
    TCLong = LongWord;
  {$ELSE}
    TCLong = NativeUInt;
  {$ENDIF}
  ```

  Measured effect (matches C dumps exactly):

- **win64 / winarm64** — `TAVIOContext` sizeof: 200; `checksum` offset / size: 100 / 4; `checksum_ptr` offset: 104
- **win32** — `TAVIOContext` sizeof: 136; `checksum` offset / size: 68 / 4; `checksum_ptr` offset: 72
- **linux64 / linux-arm64 / linux-loongarch64 / freebsd-x64 / macos-x64 / macos-arm64 / android-arm64** — `TAVIOContext` sizeof: 208; `checksum` offset / size: 104 / 8; `checksum_ptr` offset: 112

* `sizeof` of other representative records (all 64-bit targets identical):
  `AVCodecContext` 864, `AVFormatContext` 480, `AVFrame` 424, `AVStream` 216,
  `AVPacket` 104, `AVCodecParameters` 184, `AVClass` 80, `AVOption` 64,
  `AVHWDeviceContext` 40, `AVHWFramesContext` 80.

## Actual Pascal compiler cross-check

To ensure the Pascal layout model itself follows the real compilers (not just
C rules), a probe printed `SizeOf` and the address offset of every one of the
491 fields using the real `Z.FFMPEG.pas` unit + `Z.FFMPEG.Structs.inc`:

* FPC 3.2.2 (`x86_64-win64`): compiled and ran; **491/491 fields, 32/32
  sizeof values match, 0 mismatches**.
* Delphi 13 (37.0) `dcc64` Win64: compiled and ran; **0 mismatches**.
* Delphi 13 (37.0) `dcc32` Win32: compiled and ran; **0 mismatches**.
* For the seven LP64 targets the Pascal compiler was not executed here; their
  layouts come from the same binding declarations (with `TCLong = NativeUInt`
  = 8 bytes) and were matched against the target-specific C compiler dumps.
  `dccosx64`/`dcclinux64`/etc. were not run to completion because no target
  SDK was installed for linking.

## Reproduce

The audit scripts lived in `<temp>\structcheck` during the check and were
removed with `<temp>` afterwards (workspace rule). The method is: parse the
record bodies from `Z.FFMPEG.Structs.inc`/`TAVRational`, dump C layouts with
`clang -Xclang -fdump-record-layouts` against `downloads\headers` per target
triple, and compare offsets/sizes in the order above.

Conclusion: the Pascal binding's data structures are ABI-exact on all ten
targets; combined with the 228/228 exported-symbol check (`kb/84`), there is no
layout or symbol reason why the compiled shared libraries would not work on
the five not-yet-executed targets. Runtime execution on those targets is still
a separate, unverified step.