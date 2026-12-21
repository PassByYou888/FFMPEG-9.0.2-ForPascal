# 86 - ABI record layout detailed results (2026-12-18)

Companion to `kb/85-abi-struct-layout-20261218.md`: this file records the complete
per-record `sizeof`/alignment table and all 491 field offsets used in the ABI
alignment audit, so the result can be cited, broadcast and checked without re-running
the tools.

## 1. Result

* **32 ABI records** (31 from `Z.FFMPEG.Structs.inc` plus `TAVRational` from
  `Z.FFMPEG.pas`) and **491 fields** were checked.
* **All 10 prebuilt targets: 0 differences** in record `sizeof`, record alignment,
  field order, or field byte offset against FFmpeg 9.0.2 C headers.
* No record is a prefix-only mapping: every record ends on its last C field.
* Only one field is platform-dependent between the Windows 64-bit and LP64 ABI
  classes: `AVIOContext.checksum` (`unsigned long` = `TCLong`: 4 bytes on Windows,
  8 bytes on LP64). `AVIOContext` is 200 bytes on win64/winarm64, 136 on win32 and
  208 on the seven LP64 targets.
* Win32 differs from all 64-bit targets because pointers are 4 bytes instead of 8
  (26 of the 32 records change size; list in section 5).

## 2. Targets and ABI classes

- **Win64 / LLP64** — Targets: `win64`, `winarm64`; Pointer: 8; C `long`: 4; Scalar notes: enums 4; Int64/Double 8-byte aligned
- **Win32 / ILP32** — Targets: `win32`; Pointer: 4; C `long`: 4; Scalar notes: enums 4; Int64/Double 8-byte aligned
- **LP64** — Targets: `linux64`, `linux-arm64`, `linux-loongarch64`, `freebsd-x64`, `macos-x64`, `macos-arm64`, `android-arm64`; Pointer: 8; C `long`: 8; Scalar notes: enums 4; Int64/Double/Pointer 8-byte aligned

The seven LP64 targets have identical layouts for all 32 records (verified against
the per-target C dumps in the original audit); the table therefore shows one
`LP64` column. `win64` and `winarm64` are also identical. The only layout split
inside the 64-bit group is Windows vs LP64 at `AVIOContext.checksum`.

## 3. Verification matrix

- **`win64`** — C compiler layout dump: `zig cc` 0.17.0, `x86_64-windows-gnu` (re-run 2026-12-18); Pascal compiler probe: FPC 3.2.2 Win64 + Delphi 13 `dcc64` (both run); Field mismatches: 0 / 0
- **`win32`** — C compiler layout dump: `zig cc` 0.17.0, `x86-windows-gnu` (re-run 2026-12-18); Pascal compiler probe: Delphi 13 `dcc32` (run); Field mismatches: 0
- **`linux64`** — C compiler layout dump: `zig cc` 0.17.0, `x86_64-linux-gnu` (re-run 2026-12-18); Pascal compiler probe: C-layout comparison only; Field mismatches: 0
- **`linux-arm64`** — C compiler layout dump: `zig cc` 0.17.0, `aarch64-linux-gnu` (original audit); Pascal compiler probe: C-layout comparison only; Field mismatches: 0
- **`linux-loongarch64`** — C compiler layout dump: `zig cc` 0.17.0, `loongarch64-linux-gnu` (original audit); Pascal compiler probe: C-layout comparison only; Field mismatches: 0
- **`freebsd-x64`** — C compiler layout dump: `zig cc` 0.17.0, `x86_64-freebsd` (original audit); Pascal compiler probe: C-layout comparison only; Field mismatches: 0
- **`macos-x64`** — C compiler layout dump: `zig cc` 0.17.0, `x86_64-macos.10.13` (original audit); Pascal compiler probe: C-layout comparison only; Field mismatches: 0
- **`macos-arm64`** — C compiler layout dump: `zig cc` 0.17.0, `aarch64-macos.11.0` (original audit); Pascal compiler probe: C-layout comparison only; Field mismatches: 0
- **`android-arm64`** — C compiler layout dump: Android NDK r27c clang, `aarch64-linux-android21` (original audit); Pascal compiler probe: C-layout comparison only; Field mismatches: 0
- **`winarm64`** — C compiler layout dump: `zig cc` 0.17.0, `aarch64-windows-gnu` (original audit); Pascal compiler probe: shares Win64 ABI class; Field mismatches: 0

For `win64`/`win32`, the re-run compared the real Pascal compiler output against
the C compiler dump: 32 records, 491 fields, 0 differences each. FPC Win64 and
Delphi Win64 output were byte-identical (523 probe lines: 32 `REC` + 491 `FIELD`).

## 4. Record-level sizeof and alignment (all 32 records)

Columns: `align` = `win32 / win64+winarm64 / LP64`; sizes in bytes.

- **1** — Pascal record: `TAVRational`; C struct: `AVRational`; Fields: 2; align (W32/W64/LP64): 4 / 4 / 4; sizeof W32: 8; sizeof W64/ARM64: 8; sizeof LP64: 8
- **2** — Pascal record: `TAVBufferRef`; C struct: `AVBufferRef`; Fields: 3; align (W32/W64/LP64): 4 / 8 / 8; sizeof W32: 12; sizeof W64/ARM64: 24; sizeof LP64: 24
- **3** — Pascal record: `TAVDictionaryEntry`; C struct: `AVDictionaryEntry`; Fields: 2; align (W32/W64/LP64): 4 / 8 / 8; sizeof W32: 8; sizeof W64/ARM64: 16; sizeof LP64: 16
- **4** — Pascal record: `TAVOption`; C struct: `AVOption`; Fields: 9; align (W32/W64/LP64): 8 / 8 / 8; sizeof W32: 48; sizeof W64/ARM64: 64; sizeof LP64: 64
- **5** — Pascal record: `TAVClass`; C struct: `AVClass`; Fields: 12; align (W32/W64/LP64): 4 / 8 / 8; sizeof W32: 48; sizeof W64/ARM64: 80; sizeof LP64: 80
- **6** — Pascal record: `TAVChannelCustom`; C struct: `AVChannelCustom`; Fields: 3; align (W32/W64/LP64): 4 / 8 / 8; sizeof W32: 24; sizeof W64/ARM64: 32; sizeof LP64: 32
- **7** — Pascal record: `TAVChannelLayout`; C struct: `AVChannelLayout`; Fields: 4; align (W32/W64/LP64): 8 / 8 / 8; sizeof W32: 24; sizeof W64/ARM64: 24; sizeof LP64: 24
- **8** — Pascal record: `TAVComponentDescriptor`; C struct: `AVComponentDescriptor`; Fields: 5; align (W32/W64/LP64): 4 / 4 / 4; sizeof W32: 20; sizeof W64/ARM64: 20; sizeof LP64: 20
- **9** — Pascal record: `TAVPixFmtDescriptor`; C struct: `AVPixFmtDescriptor`; Fields: 7; align (W32/W64/LP64): 8 / 8 / 8; sizeof W32: 104; sizeof W64/ARM64: 112; sizeof LP64: 112
- **10** — Pascal record: `TAVFrameSideData`; C struct: `AVFrameSideData`; Fields: 5; align (W32/W64/LP64): 4 / 8 / 8; sizeof W32: 20; sizeof W64/ARM64: 40; sizeof LP64: 40
- **11** — Pascal record: `TAVFrame`; C struct: `AVFrame`; Fields: 40; align (W32/W64/LP64): 8 / 8 / 8; sizeof W32: 296; sizeof W64/ARM64: 424; sizeof LP64: 424
- **12** — Pascal record: `TRcOverride`; C struct: `RcOverride`; Fields: 4; align (W32/W64/LP64): 4 / 4 / 4; sizeof W32: 16; sizeof W64/ARM64: 16; sizeof LP64: 16
- **13** — Pascal record: `TAVProfile`; C struct: `AVProfile`; Fields: 2; align (W32/W64/LP64): 4 / 8 / 8; sizeof W32: 8; sizeof W64/ARM64: 16; sizeof LP64: 16
- **14** — Pascal record: `TAVCodecDescriptor`; C struct: `AVCodecDescriptor`; Fields: 7; align (W32/W64/LP64): 4 / 8 / 8; sizeof W32: 28; sizeof W64/ARM64: 48; sizeof LP64: 48
- **15** — Pascal record: `TAVCodec`; C struct: `AVCodec`; Fields: 9; align (W32/W64/LP64): 4 / 8 / 8; sizeof W32: 36; sizeof W64/ARM64: 56; sizeof LP64: 56
- **16** — Pascal record: `TAVPacketSideData`; C struct: `AVPacketSideData`; Fields: 3; align (W32/W64/LP64): 4 / 8 / 8; sizeof W32: 12; sizeof W64/ARM64: 24; sizeof LP64: 24
- **17** — Pascal record: `TAVPacket`; C struct: `AVPacket`; Fields: 14; align (W32/W64/LP64): 8 / 8 / 8; sizeof W32: 80; sizeof W64/ARM64: 104; sizeof LP64: 104
- **18** — Pascal record: `TAVCodecParameters`; C struct: `AVCodecParameters`; Fields: 32; align (W32/W64/LP64): 8 / 8 / 8; sizeof W32: 168; sizeof W64/ARM64: 184; sizeof LP64: 184
- **19** — Pascal record: `TAVCodecContext`; C struct: `AVCodecContext`; Fields: 151; align (W32/W64/LP64): 8 / 8 / 8; sizeof W32: 744; sizeof W64/ARM64: 864; sizeof LP64: 864
- **20** — Pascal record: `TAVIOInterruptCB`; C struct: `AVIOInterruptCB`; Fields: 2; align (W32/W64/LP64): 4 / 8 / 8; sizeof W32: 8; sizeof W64/ARM64: 16; sizeof LP64: 16
- **21** — Pascal record: `TAVChapter`; C struct: `AVChapter`; Fields: 5; align (W32/W64/LP64): 8 / 8 / 8; sizeof W32: 40; sizeof W64/ARM64: 40; sizeof LP64: 40
- **22** — Pascal record: `TAVStream`; C struct: `AVStream`; Fields: 18; align (W32/W64/LP64): 8 / 8 / 8; sizeof W32: 184; sizeof W64/ARM64: 216; sizeof LP64: 216
- **23** — Pascal record: `TAVInputFormat`; C struct: `AVInputFormat`; Fields: 7; align (W32/W64/LP64): 4 / 8 / 8; sizeof W32: 28; sizeof W64/ARM64: 56; sizeof LP64: 56
- **24** — Pascal record: `TAVOutputFormat`; C struct: `AVOutputFormat`; Fields: 10; align (W32/W64/LP64): 4 / 8 / 8; sizeof W32: 40; sizeof W64/ARM64: 64; sizeof LP64: 64
- **25** — Pascal record: `TAVFormatContext`; C struct: `AVFormatContext`; Fields: 75; align (W32/W64/LP64): 8 / 8 / 8; sizeof W32: 368; sizeof W64/ARM64: 480; sizeof LP64: 480
- **26** — Pascal record: `TAVIOContext`; C struct: `AVIOContext`; Fields: 29; align (W32/W64/LP64): 8 / 8 / 8; sizeof W32: 136; sizeof W64/ARM64: 200; sizeof LP64: 208
- **27** — Pascal record: `TAVDeviceInfo`; C struct: `AVDeviceInfo`; Fields: 4; align (W32/W64/LP64): 4 / 8 / 8; sizeof W32: 16; sizeof W64/ARM64: 32; sizeof LP64: 32
- **28** — Pascal record: `TAVDeviceInfoList`; C struct: `AVDeviceInfoList`; Fields: 3; align (W32/W64/LP64): 4 / 8 / 8; sizeof W32: 12; sizeof W64/ARM64: 16; sizeof LP64: 16
- **29** — Pascal record: `TAVFilterInOut`; C struct: `AVFilterInOut`; Fields: 4; align (W32/W64/LP64): 4 / 8 / 8; sizeof W32: 16; sizeof W64/ARM64: 32; sizeof LP64: 32
- **30** — Pascal record: `TAVHWDeviceContext`; C struct: `AVHWDeviceContext`; Fields: 5; align (W32/W64/LP64): 4 / 8 / 8; sizeof W32: 20; sizeof W64/ARM64: 40; sizeof LP64: 40
- **31** — Pascal record: `TAVHWFramesContext`; C struct: `AVHWFramesContext`; Fields: 12; align (W32/W64/LP64): 4 / 8 / 8; sizeof W32: 48; sizeof W64/ARM64: 80; sizeof LP64: 80
- **32** — Pascal record: `TAVCodecHWConfig`; C struct: `AVCodecHWConfig`; Fields: 3; align (W32/W64/LP64): 4 / 4 / 4; sizeof W32: 12; sizeof W64/ARM64: 12; sizeof LP64: 12

Notes:
* `TAVRational` is declared in `Z.FFMPEG.pas`; the other 31 records are in
  `Z.FFMPEG.Structs.inc`.
* Opaque `record end` forward types (`TAVBuffer`, `TAVFilterContext`, ...) have no
  ABI layout by design and are not part of the 32 records.

## 5. Platform-dependent layouts

### 5.1 `TCLong` / `AVIOContext.checksum`

`AVIOContext.checksum` is C `unsigned long`. In the binding:

```pascal
{$IFDEF MSWINDOWS}
  TCLong = LongWord;
{$ELSE}
  TCLong = NativeUInt;
{$ENDIF}
```

`unsigned long` is 4 bytes on all Windows targets (LLP64 and ILP32) and 8 bytes
on LP64. Its alignment also changes from 4 to 8, which shifts `checksum` from
offset 100 to 104 on 64-bit targets and shifts every following field by 8 bytes.

`TAVIOContext` complete field offsets:

- **1** — Field: `av_class`; Win32: 0; Win64/winarm64: 0; LP64: 0; LP64 - Win64: +0
- **2** — Field: `buffer`; Win32: 4; Win64/winarm64: 8; LP64: 8; LP64 - Win64: +0
- **3** — Field: `buffer_size`; Win32: 8; Win64/winarm64: 16; LP64: 16; LP64 - Win64: +0
- **4** — Field: `buf_ptr`; Win32: 12; Win64/winarm64: 24; LP64: 24; LP64 - Win64: +0
- **5** — Field: `buf_end`; Win32: 16; Win64/winarm64: 32; LP64: 32; LP64 - Win64: +0
- **6** — Field: `opaque`; Win32: 20; Win64/winarm64: 40; LP64: 40; LP64 - Win64: +0
- **7** — Field: `read_packet`; Win32: 24; Win64/winarm64: 48; LP64: 48; LP64 - Win64: +0
- **8** — Field: `write_packet`; Win32: 28; Win64/winarm64: 56; LP64: 56; LP64 - Win64: +0
- **9** — Field: `seek`; Win32: 32; Win64/winarm64: 64; LP64: 64; LP64 - Win64: +0
- **10** — Field: `pos`; Win32: 40; Win64/winarm64: 72; LP64: 72; LP64 - Win64: +0
- **11** — Field: `eof_reached`; Win32: 48; Win64/winarm64: 80; LP64: 80; LP64 - Win64: +0
- **12** — Field: `error`; Win32: 52; Win64/winarm64: 84; LP64: 84; LP64 - Win64: +0
- **13** — Field: `write_flag`; Win32: 56; Win64/winarm64: 88; LP64: 88; LP64 - Win64: +0
- **14** — Field: `max_packet_size`; Win32: 60; Win64/winarm64: 92; LP64: 92; LP64 - Win64: +0
- **15** — Field: `min_packet_size`; Win32: 64; Win64/winarm64: 96; LP64: 96; LP64 - Win64: +0
- **16** — Field: `checksum`; Win32: 68; Win64/winarm64: 100; LP64: 104; LP64 - Win64: +4
- **17** — Field: `checksum_ptr`; Win32: 72; Win64/winarm64: 104; LP64: 112; LP64 - Win64: +8
- **18** — Field: `update_checksum`; Win32: 76; Win64/winarm64: 112; LP64: 120; LP64 - Win64: +8
- **19** — Field: `read_pause`; Win32: 80; Win64/winarm64: 120; LP64: 128; LP64 - Win64: +8
- **20** — Field: `read_seek`; Win32: 84; Win64/winarm64: 128; LP64: 136; LP64 - Win64: +8
- **21** — Field: `seekable`; Win32: 88; Win64/winarm64: 136; LP64: 144; LP64 - Win64: +8
- **22** — Field: `direct`; Win32: 92; Win64/winarm64: 140; LP64: 148; LP64 - Win64: +8
- **23** — Field: `protocol_whitelist`; Win32: 96; Win64/winarm64: 144; LP64: 152; LP64 - Win64: +8
- **24** — Field: `protocol_blacklist`; Win32: 100; Win64/winarm64: 152; LP64: 160; LP64 - Win64: +8
- **25** — Field: `write_data_type`; Win32: 104; Win64/winarm64: 160; LP64: 168; LP64 - Win64: +8
- **26** — Field: `ignore_boundary_point`; Win32: 108; Win64/winarm64: 168; LP64: 176; LP64 - Win64: +8
- **27** — Field: `buf_ptr_max`; Win32: 112; Win64/winarm64: 176; LP64: 184; LP64 - Win64: +8
- **28** — Field: `bytes_read`; Win32: 120; Win64/winarm64: 184; LP64: 192; LP64 - Win64: +8
- **29** — Field: `bytes_written`; Win32: 128; Win64/winarm64: 192; LP64: 200; LP64 - Win64: +8
- Field: **sizeof / align**; Win32: **136 / 8**; Win64/winarm64: **200 / 8**; LP64: **208 / 8**; LP64 - Win64: **+8**

### 5.2 Records whose size changes on win32

Win32 has 4-byte pointers; all 64-bit targets have 8-byte pointers. The records
below change `sizeof` between `win32` and the 64-bit ABI classes.

Unchanged-size records (6): `TAVRational` (8), `TAVChannelLayout` (24), `TAVComponentDescriptor` (20), `TRcOverride` (16), `TAVChapter` (40), `TAVCodecHWConfig` (12).

- **`TAVBufferRef`** — sizeof W32: 12; sizeof W64/ARM64: 24; 64-bit - W32: +12
- **`TAVDictionaryEntry`** — sizeof W32: 8; sizeof W64/ARM64: 16; 64-bit - W32: +8
- **`TAVOption`** — sizeof W32: 48; sizeof W64/ARM64: 64; 64-bit - W32: +16
- **`TAVClass`** — sizeof W32: 48; sizeof W64/ARM64: 80; 64-bit - W32: +32
- **`TAVChannelCustom`** — sizeof W32: 24; sizeof W64/ARM64: 32; 64-bit - W32: +8
- **`TAVPixFmtDescriptor`** — sizeof W32: 104; sizeof W64/ARM64: 112; 64-bit - W32: +8
- **`TAVFrameSideData`** — sizeof W32: 20; sizeof W64/ARM64: 40; 64-bit - W32: +20
- **`TAVFrame`** — sizeof W32: 296; sizeof W64/ARM64: 424; 64-bit - W32: +128
- **`TAVProfile`** — sizeof W32: 8; sizeof W64/ARM64: 16; 64-bit - W32: +8
- **`TAVCodecDescriptor`** — sizeof W32: 28; sizeof W64/ARM64: 48; 64-bit - W32: +20
- **`TAVCodec`** — sizeof W32: 36; sizeof W64/ARM64: 56; 64-bit - W32: +20
- **`TAVPacketSideData`** — sizeof W32: 12; sizeof W64/ARM64: 24; 64-bit - W32: +12
- **`TAVPacket`** — sizeof W32: 80; sizeof W64/ARM64: 104; 64-bit - W32: +24
- **`TAVCodecParameters`** — sizeof W32: 168; sizeof W64/ARM64: 184; 64-bit - W32: +16
- **`TAVCodecContext`** — sizeof W32: 744; sizeof W64/ARM64: 864; 64-bit - W32: +120
- **`TAVIOInterruptCB`** — sizeof W32: 8; sizeof W64/ARM64: 16; 64-bit - W32: +8
- **`TAVStream`** — sizeof W32: 184; sizeof W64/ARM64: 216; 64-bit - W32: +32
- **`TAVInputFormat`** — sizeof W32: 28; sizeof W64/ARM64: 56; 64-bit - W32: +28
- **`TAVOutputFormat`** — sizeof W32: 40; sizeof W64/ARM64: 64; 64-bit - W32: +24
- **`TAVFormatContext`** — sizeof W32: 368; sizeof W64/ARM64: 480; 64-bit - W32: +112
- **`TAVIOContext`** — sizeof W32: 136; sizeof W64/ARM64: 200; 64-bit - W32: +64
- **`TAVDeviceInfo`** — sizeof W32: 16; sizeof W64/ARM64: 32; 64-bit - W32: +16
- **`TAVDeviceInfoList`** — sizeof W32: 12; sizeof W64/ARM64: 16; 64-bit - W32: +4
- **`TAVFilterInOut`** — sizeof W32: 16; sizeof W64/ARM64: 32; 64-bit - W32: +16
- **`TAVHWDeviceContext`** — sizeof W32: 20; sizeof W64/ARM64: 40; 64-bit - W32: +20
- **`TAVHWFramesContext`** — sizeof W32: 48; sizeof W64/ARM64: 80; 64-bit - W32: +32

Alignment on win32 is 4 for records that contain only 4-byte scalars and
pointers, and 8 where Int64/Double fields force 8-byte alignment; exact values
for every record are in section 4.

## 6. Pascal compiler probe validation

A probe using the real `Z.FFMPEG.pas` unit printed `SizeOf`, alignment and the
offset of every field (`NativeUInt(@V.field) - NativeUInt(@V)`), then the output
was compared with the C dump of the same target:

- **FPC 3.2.2 (`ppcx64`)** — Target: Win64; Records: 32; Fields: 491; sizeof/align mismatches: 0; Field offset mismatches: 0
- **Delphi 13 (37.0) `dcc64`** — Target: Win64; Records: 32; Fields: 491; sizeof/align mismatches: 0; Field offset mismatches: 0
- **Delphi 13 (37.0) `dcc32`** — Target: Win32; Records: 32; Fields: 491; sizeof/align mismatches: 0; Field offset mismatches: 0

The FPC Win64 and Delphi Win64 probe outputs were identical line-for-line. The
seven LP64 targets were not run through a Pascal compiler on this machine (no
target SDK/RTL setup); their offsets in this document come from the C compiler
dumps of FFmpeg 9.0.2 headers, and the binding declarations were checked against
those dumps by type model (`TCLong = NativeUInt` on non-Windows, 4-byte enums,
C record packing).

## 7. Field name mapping (Pascal vs C)

All fields are identical except Pascal keyword/name adaptations:

- **`type_`** — C field: `type`; Records: `TAVCodecDescriptor`, `TAVCodec`, `TAVFrameSideData`, `TAVPacketSideData`, `TAVHWDeviceContext`
- **`opt_type`** — C field: `type`; Records: `TAVOption`
- **`unit_`** — C field: `unit`; Records: `TAVOption`
- **`end_`** — C field: `end`; Records: `TAVChapter`
- **`next_`** — C field: `next`; Records: `TAVFilterInOut`

Record names follow `T` + C struct name (`TAVFrame` = `struct AVFrame`), with
`TRcOverride` = `struct RcOverride`.

## 8. Complete field offset tables (491 fields)

Offsets in bytes from the start of the record. `LP64 - W64` is `0` for every
field in every record except `TAVIOContext.checksum` and the fields that follow
it (see 5.1).

### `TAVRational` (`struct AVRational`, 2 fields, sizeof W32 8 / W64 8 / LP64 8)

- **`num`** — C name: -; W32: 0; W64: 0; LP64: 0
- **`den`** — C name: -; W32: 4; W64: 4; LP64: 4

### `TAVBufferRef` (`struct AVBufferRef`, 3 fields, sizeof W32 12 / W64 24 / LP64 24)

- **`buffer`** — C name: -; W32: 0; W64: 0; LP64: 0
- **`data`** — C name: -; W32: 4; W64: 8; LP64: 8
- **`size`** — C name: -; W32: 8; W64: 16; LP64: 16

### `TAVDictionaryEntry` (`struct AVDictionaryEntry`, 2 fields, sizeof W32 8 / W64 16 / LP64 16)

- **`key`** — C name: -; W32: 0; W64: 0; LP64: 0
- **`value`** — C name: -; W32: 4; W64: 8; LP64: 8

### `TAVOption` (`struct AVOption`, 9 fields, sizeof W32 48 / W64 64 / LP64 64)

- **`name`** — C name: -; W32: 0; W64: 0; LP64: 0
- **`help`** — C name: -; W32: 4; W64: 8; LP64: 8
- **`offset`** — C name: -; W32: 8; W64: 16; LP64: 16
- **`opt_type`** — C name: `type`; W32: 12; W64: 20; LP64: 20
- **`default_val`** — C name: -; W32: 16; W64: 24; LP64: 24
- **`min`** — C name: -; W32: 24; W64: 32; LP64: 32
- **`max`** — C name: -; W32: 32; W64: 40; LP64: 40
- **`flags`** — C name: -; W32: 40; W64: 48; LP64: 48
- **`unit_`** — C name: `unit`; W32: 44; W64: 56; LP64: 56

### `TAVClass` (`struct AVClass`, 12 fields, sizeof W32 48 / W64 80 / LP64 80)

- **`class_name`** — C name: -; W32: 0; W64: 0; LP64: 0
- **`item_name`** — C name: -; W32: 4; W64: 8; LP64: 8
- **`option`** — C name: -; W32: 8; W64: 16; LP64: 16
- **`version`** — C name: -; W32: 12; W64: 24; LP64: 24
- **`log_level_offset_offset`** — C name: -; W32: 16; W64: 28; LP64: 28
- **`parent_log_context_offset`** — C name: -; W32: 20; W64: 32; LP64: 32
- **`category`** — C name: -; W32: 24; W64: 36; LP64: 36
- **`get_category`** — C name: -; W32: 28; W64: 40; LP64: 40
- **`query_ranges`** — C name: -; W32: 32; W64: 48; LP64: 48
- **`child_next`** — C name: -; W32: 36; W64: 56; LP64: 56
- **`child_class_iterate`** — C name: -; W32: 40; W64: 64; LP64: 64
- **`state_flags_offset`** — C name: -; W32: 44; W64: 72; LP64: 72

### `TAVChannelCustom` (`struct AVChannelCustom`, 3 fields, sizeof W32 24 / W64 32 / LP64 32)

- **`id`** — C name: -; W32: 0; W64: 0; LP64: 0
- **`name`** — C name: -; W32: 4; W64: 4; LP64: 4
- **`opaque`** — C name: -; W32: 20; W64: 24; LP64: 24

### `TAVChannelLayout` (`struct AVChannelLayout`, 4 fields, sizeof W32 24 / W64 24 / LP64 24)

- **`order`** — C name: -; W32: 0; W64: 0; LP64: 0
- **`nb_channels`** — C name: -; W32: 4; W64: 4; LP64: 4
- **`u`** — C name: -; W32: 8; W64: 8; LP64: 8
- **`opaque`** — C name: -; W32: 16; W64: 16; LP64: 16

### `TAVComponentDescriptor` (`struct AVComponentDescriptor`, 5 fields, sizeof W32 20 / W64 20 / LP64 20)

- **`plane`** — C name: -; W32: 0; W64: 0; LP64: 0
- **`step`** — C name: -; W32: 4; W64: 4; LP64: 4
- **`offset`** — C name: -; W32: 8; W64: 8; LP64: 8
- **`shift`** — C name: -; W32: 12; W64: 12; LP64: 12
- **`depth`** — C name: -; W32: 16; W64: 16; LP64: 16

### `TAVPixFmtDescriptor` (`struct AVPixFmtDescriptor`, 7 fields, sizeof W32 104 / W64 112 / LP64 112)

- **`name`** — C name: -; W32: 0; W64: 0; LP64: 0
- **`nb_components`** — C name: -; W32: 4; W64: 8; LP64: 8
- **`log2_chroma_w`** — C name: -; W32: 5; W64: 9; LP64: 9
- **`log2_chroma_h`** — C name: -; W32: 6; W64: 10; LP64: 10
- **`flags`** — C name: -; W32: 8; W64: 16; LP64: 16
- **`comp`** — C name: -; W32: 16; W64: 24; LP64: 24
- **`alias`** — C name: -; W32: 96; W64: 104; LP64: 104

### `TAVFrameSideData` (`struct AVFrameSideData`, 5 fields, sizeof W32 20 / W64 40 / LP64 40)

- **`type_`** — C name: `type`; W32: 0; W64: 0; LP64: 0
- **`data`** — C name: -; W32: 4; W64: 8; LP64: 8
- **`size`** — C name: -; W32: 8; W64: 16; LP64: 16
- **`metadata`** — C name: -; W32: 12; W64: 24; LP64: 24
- **`buf`** — C name: -; W32: 16; W64: 32; LP64: 32

### `TAVFrame` (`struct AVFrame`, 40 fields, sizeof W32 296 / W64 424 / LP64 424)

- **`data`** — C name: -; W32: 0; W64: 0; LP64: 0
- **`linesize`** — C name: -; W32: 32; W64: 64; LP64: 64
- **`extended_data`** — C name: -; W32: 64; W64: 96; LP64: 96
- **`width`** — C name: -; W32: 68; W64: 104; LP64: 104
- **`height`** — C name: -; W32: 72; W64: 108; LP64: 108
- **`nb_samples`** — C name: -; W32: 76; W64: 112; LP64: 112
- **`format`** — C name: -; W32: 80; W64: 116; LP64: 116
- **`pict_type`** — C name: -; W32: 84; W64: 120; LP64: 120
- **`sample_aspect_ratio`** — C name: -; W32: 88; W64: 124; LP64: 124
- **`pts`** — C name: -; W32: 96; W64: 136; LP64: 136
- **`pkt_dts`** — C name: -; W32: 104; W64: 144; LP64: 144
- **`time_base`** — C name: -; W32: 112; W64: 152; LP64: 152
- **`quality`** — C name: -; W32: 120; W64: 160; LP64: 160
- **`opaque`** — C name: -; W32: 124; W64: 168; LP64: 168
- **`repeat_pict`** — C name: -; W32: 128; W64: 176; LP64: 176
- **`sample_rate`** — C name: -; W32: 132; W64: 180; LP64: 180
- **`buf`** — C name: -; W32: 136; W64: 184; LP64: 184
- **`extended_buf`** — C name: -; W32: 168; W64: 248; LP64: 248
- **`nb_extended_buf`** — C name: -; W32: 172; W64: 256; LP64: 256
- **`side_data`** — C name: -; W32: 176; W64: 264; LP64: 264
- **`nb_side_data`** — C name: -; W32: 180; W64: 272; LP64: 272
- **`flags`** — C name: -; W32: 184; W64: 276; LP64: 276
- **`color_range`** — C name: -; W32: 188; W64: 280; LP64: 280
- **`color_primaries`** — C name: -; W32: 192; W64: 284; LP64: 284
- **`color_trc`** — C name: -; W32: 196; W64: 288; LP64: 288
- **`colorspace`** — C name: -; W32: 200; W64: 292; LP64: 292
- **`chroma_location`** — C name: -; W32: 204; W64: 296; LP64: 296
- **`best_effort_timestamp`** — C name: -; W32: 208; W64: 304; LP64: 304
- **`metadata`** — C name: -; W32: 216; W64: 312; LP64: 312
- **`decode_error_flags`** — C name: -; W32: 220; W64: 320; LP64: 320
- **`hw_frames_ctx`** — C name: -; W32: 224; W64: 328; LP64: 328
- **`opaque_ref`** — C name: -; W32: 228; W64: 336; LP64: 336
- **`crop_top`** — C name: -; W32: 232; W64: 344; LP64: 344
- **`crop_bottom`** — C name: -; W32: 236; W64: 352; LP64: 352
- **`crop_left`** — C name: -; W32: 240; W64: 360; LP64: 360
- **`crop_right`** — C name: -; W32: 244; W64: 368; LP64: 368
- **`private_ref`** — C name: -; W32: 248; W64: 376; LP64: 376
- **`ch_layout`** — C name: -; W32: 256; W64: 384; LP64: 384
- **`duration`** — C name: -; W32: 280; W64: 408; LP64: 408
- **`alpha_mode`** — C name: -; W32: 288; W64: 416; LP64: 416

### `TRcOverride` (`struct RcOverride`, 4 fields, sizeof W32 16 / W64 16 / LP64 16)

- **`start_frame`** — C name: -; W32: 0; W64: 0; LP64: 0
- **`end_frame`** — C name: -; W32: 4; W64: 4; LP64: 4
- **`qscale`** — C name: -; W32: 8; W64: 8; LP64: 8
- **`quality_factor`** — C name: -; W32: 12; W64: 12; LP64: 12

### `TAVProfile` (`struct AVProfile`, 2 fields, sizeof W32 8 / W64 16 / LP64 16)

- **`profile`** — C name: -; W32: 0; W64: 0; LP64: 0
- **`name`** — C name: -; W32: 4; W64: 8; LP64: 8

### `TAVCodecDescriptor` (`struct AVCodecDescriptor`, 7 fields, sizeof W32 28 / W64 48 / LP64 48)

- **`id`** — C name: -; W32: 0; W64: 0; LP64: 0
- **`type_`** — C name: `type`; W32: 4; W64: 4; LP64: 4
- **`name`** — C name: -; W32: 8; W64: 8; LP64: 8
- **`long_name`** — C name: -; W32: 12; W64: 16; LP64: 16
- **`props`** — C name: -; W32: 16; W64: 24; LP64: 24
- **`mime_types`** — C name: -; W32: 20; W64: 32; LP64: 32
- **`profiles`** — C name: -; W32: 24; W64: 40; LP64: 40

### `TAVCodec` (`struct AVCodec`, 9 fields, sizeof W32 36 / W64 56 / LP64 56)

- **`name`** — C name: -; W32: 0; W64: 0; LP64: 0
- **`long_name`** — C name: -; W32: 4; W64: 8; LP64: 8
- **`type_`** — C name: `type`; W32: 8; W64: 16; LP64: 16
- **`id`** — C name: -; W32: 12; W64: 20; LP64: 20
- **`capabilities`** — C name: -; W32: 16; W64: 24; LP64: 24
- **`max_lowres`** — C name: -; W32: 20; W64: 28; LP64: 28
- **`priv_class`** — C name: -; W32: 24; W64: 32; LP64: 32
- **`profiles`** — C name: -; W32: 28; W64: 40; LP64: 40
- **`wrapper_name`** — C name: -; W32: 32; W64: 48; LP64: 48

### `TAVPacketSideData` (`struct AVPacketSideData`, 3 fields, sizeof W32 12 / W64 24 / LP64 24)

- **`data`** — C name: -; W32: 0; W64: 0; LP64: 0
- **`size`** — C name: -; W32: 4; W64: 8; LP64: 8
- **`type_`** — C name: `type`; W32: 8; W64: 16; LP64: 16

### `TAVPacket` (`struct AVPacket`, 14 fields, sizeof W32 80 / W64 104 / LP64 104)

- **`buf`** — C name: -; W32: 0; W64: 0; LP64: 0
- **`pts`** — C name: -; W32: 8; W64: 8; LP64: 8
- **`dts`** — C name: -; W32: 16; W64: 16; LP64: 16
- **`data`** — C name: -; W32: 24; W64: 24; LP64: 24
- **`size`** — C name: -; W32: 28; W64: 32; LP64: 32
- **`stream_index`** — C name: -; W32: 32; W64: 36; LP64: 36
- **`flags`** — C name: -; W32: 36; W64: 40; LP64: 40
- **`side_data`** — C name: -; W32: 40; W64: 48; LP64: 48
- **`side_data_elems`** — C name: -; W32: 44; W64: 56; LP64: 56
- **`duration`** — C name: -; W32: 48; W64: 64; LP64: 64
- **`pos`** — C name: -; W32: 56; W64: 72; LP64: 72
- **`opaque`** — C name: -; W32: 64; W64: 80; LP64: 80
- **`opaque_ref`** — C name: -; W32: 68; W64: 88; LP64: 88
- **`time_base`** — C name: -; W32: 72; W64: 96; LP64: 96

### `TAVCodecParameters` (`struct AVCodecParameters`, 32 fields, sizeof W32 168 / W64 184 / LP64 184)

- **`codec_type`** — C name: -; W32: 0; W64: 0; LP64: 0
- **`codec_id`** — C name: -; W32: 4; W64: 4; LP64: 4
- **`codec_tag`** — C name: -; W32: 8; W64: 8; LP64: 8
- **`extradata`** — C name: -; W32: 12; W64: 16; LP64: 16
- **`extradata_size`** — C name: -; W32: 16; W64: 24; LP64: 24
- **`coded_side_data`** — C name: -; W32: 20; W64: 32; LP64: 32
- **`nb_coded_side_data`** — C name: -; W32: 24; W64: 40; LP64: 40
- **`format`** — C name: -; W32: 28; W64: 44; LP64: 44
- **`bit_rate`** — C name: -; W32: 32; W64: 48; LP64: 48
- **`bits_per_coded_sample`** — C name: -; W32: 40; W64: 56; LP64: 56
- **`bits_per_raw_sample`** — C name: -; W32: 44; W64: 60; LP64: 60
- **`profile`** — C name: -; W32: 48; W64: 64; LP64: 64
- **`level`** — C name: -; W32: 52; W64: 68; LP64: 68
- **`width`** — C name: -; W32: 56; W64: 72; LP64: 72
- **`height`** — C name: -; W32: 60; W64: 76; LP64: 76
- **`sample_aspect_ratio`** — C name: -; W32: 64; W64: 80; LP64: 80
- **`framerate`** — C name: -; W32: 72; W64: 88; LP64: 88
- **`field_order`** — C name: -; W32: 80; W64: 96; LP64: 96
- **`color_range`** — C name: -; W32: 84; W64: 100; LP64: 100
- **`color_primaries`** — C name: -; W32: 88; W64: 104; LP64: 104
- **`color_trc`** — C name: -; W32: 92; W64: 108; LP64: 108
- **`color_space`** — C name: -; W32: 96; W64: 112; LP64: 112
- **`chroma_location`** — C name: -; W32: 100; W64: 116; LP64: 116
- **`video_delay`** — C name: -; W32: 104; W64: 120; LP64: 120
- **`ch_layout`** — C name: -; W32: 112; W64: 128; LP64: 128
- **`sample_rate`** — C name: -; W32: 136; W64: 152; LP64: 152
- **`block_align`** — C name: -; W32: 140; W64: 156; LP64: 156
- **`frame_size`** — C name: -; W32: 144; W64: 160; LP64: 160
- **`initial_padding`** — C name: -; W32: 148; W64: 164; LP64: 164
- **`trailing_padding`** — C name: -; W32: 152; W64: 168; LP64: 168
- **`seek_preroll`** — C name: -; W32: 156; W64: 172; LP64: 172
- **`alpha_mode`** — C name: -; W32: 160; W64: 176; LP64: 176

### `TAVCodecContext` (`struct AVCodecContext`, 151 fields, sizeof W32 744 / W64 864 / LP64 864)

- **`av_class`** — C name: -; W32: 0; W64: 0; LP64: 0
- **`log_level_offset`** — C name: -; W32: 4; W64: 8; LP64: 8
- **`codec_type`** — C name: -; W32: 8; W64: 12; LP64: 12
- **`codec`** — C name: -; W32: 12; W64: 16; LP64: 16
- **`codec_id`** — C name: -; W32: 16; W64: 24; LP64: 24
- **`codec_tag`** — C name: -; W32: 20; W64: 28; LP64: 28
- **`priv_data`** — C name: -; W32: 24; W64: 32; LP64: 32
- **`internal`** — C name: -; W32: 28; W64: 40; LP64: 40
- **`opaque`** — C name: -; W32: 32; W64: 48; LP64: 48
- **`bit_rate`** — C name: -; W32: 40; W64: 56; LP64: 56
- **`flags`** — C name: -; W32: 48; W64: 64; LP64: 64
- **`flags2`** — C name: -; W32: 52; W64: 68; LP64: 68
- **`extradata`** — C name: -; W32: 56; W64: 72; LP64: 72
- **`extradata_size`** — C name: -; W32: 60; W64: 80; LP64: 80
- **`time_base`** — C name: -; W32: 64; W64: 84; LP64: 84
- **`pkt_timebase`** — C name: -; W32: 72; W64: 92; LP64: 92
- **`framerate`** — C name: -; W32: 80; W64: 100; LP64: 100
- **`delay`** — C name: -; W32: 88; W64: 108; LP64: 108
- **`width`** — C name: -; W32: 92; W64: 112; LP64: 112
- **`height`** — C name: -; W32: 96; W64: 116; LP64: 116
- **`coded_width`** — C name: -; W32: 100; W64: 120; LP64: 120
- **`coded_height`** — C name: -; W32: 104; W64: 124; LP64: 124
- **`sample_aspect_ratio`** — C name: -; W32: 108; W64: 128; LP64: 128
- **`pix_fmt`** — C name: -; W32: 116; W64: 136; LP64: 136
- **`sw_pix_fmt`** — C name: -; W32: 120; W64: 140; LP64: 140
- **`color_primaries`** — C name: -; W32: 124; W64: 144; LP64: 144
- **`color_trc`** — C name: -; W32: 128; W64: 148; LP64: 148
- **`colorspace`** — C name: -; W32: 132; W64: 152; LP64: 152
- **`color_range`** — C name: -; W32: 136; W64: 156; LP64: 156
- **`chroma_sample_location`** — C name: -; W32: 140; W64: 160; LP64: 160
- **`field_order`** — C name: -; W32: 144; W64: 164; LP64: 164
- **`refs`** — C name: -; W32: 148; W64: 168; LP64: 168
- **`has_b_frames`** — C name: -; W32: 152; W64: 172; LP64: 172
- **`slice_flags`** — C name: -; W32: 156; W64: 176; LP64: 176
- **`draw_horiz_band`** — C name: -; W32: 160; W64: 184; LP64: 184
- **`get_format`** — C name: -; W32: 164; W64: 192; LP64: 192
- **`max_b_frames`** — C name: -; W32: 168; W64: 200; LP64: 200
- **`b_quant_factor`** — C name: -; W32: 172; W64: 204; LP64: 204
- **`b_quant_offset`** — C name: -; W32: 176; W64: 208; LP64: 208
- **`i_quant_factor`** — C name: -; W32: 180; W64: 212; LP64: 212
- **`i_quant_offset`** — C name: -; W32: 184; W64: 216; LP64: 216
- **`lumi_masking`** — C name: -; W32: 188; W64: 220; LP64: 220
- **`temporal_cplx_masking`** — C name: -; W32: 192; W64: 224; LP64: 224
- **`spatial_cplx_masking`** — C name: -; W32: 196; W64: 228; LP64: 228
- **`p_masking`** — C name: -; W32: 200; W64: 232; LP64: 232
- **`dark_masking`** — C name: -; W32: 204; W64: 236; LP64: 236
- **`nsse_weight`** — C name: -; W32: 208; W64: 240; LP64: 240
- **`me_cmp`** — C name: -; W32: 212; W64: 244; LP64: 244
- **`me_sub_cmp`** — C name: -; W32: 216; W64: 248; LP64: 248
- **`mb_cmp`** — C name: -; W32: 220; W64: 252; LP64: 252
- **`ildct_cmp`** — C name: -; W32: 224; W64: 256; LP64: 256
- **`dia_size`** — C name: -; W32: 228; W64: 260; LP64: 260
- **`last_predictor_count`** — C name: -; W32: 232; W64: 264; LP64: 264
- **`me_pre_cmp`** — C name: -; W32: 236; W64: 268; LP64: 268
- **`pre_dia_size`** — C name: -; W32: 240; W64: 272; LP64: 272
- **`me_subpel_quality`** — C name: -; W32: 244; W64: 276; LP64: 276
- **`me_range`** — C name: -; W32: 248; W64: 280; LP64: 280
- **`mb_decision`** — C name: -; W32: 252; W64: 284; LP64: 284
- **`intra_matrix`** — C name: -; W32: 256; W64: 288; LP64: 288
- **`inter_matrix`** — C name: -; W32: 260; W64: 296; LP64: 296
- **`chroma_intra_matrix`** — C name: -; W32: 264; W64: 304; LP64: 304
- **`intra_dc_precision`** — C name: -; W32: 268; W64: 312; LP64: 312
- **`mb_lmin`** — C name: -; W32: 272; W64: 316; LP64: 316
- **`mb_lmax`** — C name: -; W32: 276; W64: 320; LP64: 320
- **`bidir_refine`** — C name: -; W32: 280; W64: 324; LP64: 324
- **`keyint_min`** — C name: -; W32: 284; W64: 328; LP64: 328
- **`gop_size`** — C name: -; W32: 288; W64: 332; LP64: 332
- **`mv0_threshold`** — C name: -; W32: 292; W64: 336; LP64: 336
- **`slices`** — C name: -; W32: 296; W64: 340; LP64: 340
- **`sample_rate`** — C name: -; W32: 300; W64: 344; LP64: 344
- **`sample_fmt`** — C name: -; W32: 304; W64: 348; LP64: 348
- **`ch_layout`** — C name: -; W32: 312; W64: 352; LP64: 352
- **`frame_size`** — C name: -; W32: 336; W64: 376; LP64: 376
- **`block_align`** — C name: -; W32: 340; W64: 380; LP64: 380
- **`cutoff`** — C name: -; W32: 344; W64: 384; LP64: 384
- **`audio_service_type`** — C name: -; W32: 348; W64: 388; LP64: 388
- **`request_sample_fmt`** — C name: -; W32: 352; W64: 392; LP64: 392
- **`initial_padding`** — C name: -; W32: 356; W64: 396; LP64: 396
- **`trailing_padding`** — C name: -; W32: 360; W64: 400; LP64: 400
- **`seek_preroll`** — C name: -; W32: 364; W64: 404; LP64: 404
- **`get_buffer2`** — C name: -; W32: 368; W64: 408; LP64: 408
- **`bit_rate_tolerance`** — C name: -; W32: 372; W64: 416; LP64: 416
- **`global_quality`** — C name: -; W32: 376; W64: 420; LP64: 420
- **`compression_level`** — C name: -; W32: 380; W64: 424; LP64: 424
- **`qcompress`** — C name: -; W32: 384; W64: 428; LP64: 428
- **`qblur`** — C name: -; W32: 388; W64: 432; LP64: 432
- **`qmin`** — C name: -; W32: 392; W64: 436; LP64: 436
- **`qmax`** — C name: -; W32: 396; W64: 440; LP64: 440
- **`max_qdiff`** — C name: -; W32: 400; W64: 444; LP64: 444
- **`rc_buffer_size`** — C name: -; W32: 404; W64: 448; LP64: 448
- **`rc_override_count`** — C name: -; W32: 408; W64: 452; LP64: 452
- **`rc_override`** — C name: -; W32: 412; W64: 456; LP64: 456
- **`rc_max_rate`** — C name: -; W32: 416; W64: 464; LP64: 464
- **`rc_min_rate`** — C name: -; W32: 424; W64: 472; LP64: 472
- **`rc_max_available_vbv_use`** — C name: -; W32: 432; W64: 480; LP64: 480
- **`rc_min_vbv_overflow_use`** — C name: -; W32: 436; W64: 484; LP64: 484
- **`rc_initial_buffer_occupancy`** — C name: -; W32: 440; W64: 488; LP64: 488
- **`trellis`** — C name: -; W32: 444; W64: 492; LP64: 492
- **`stats_out`** — C name: -; W32: 448; W64: 496; LP64: 496
- **`stats_in`** — C name: -; W32: 452; W64: 504; LP64: 504
- **`workaround_bugs`** — C name: -; W32: 456; W64: 512; LP64: 512
- **`strict_std_compliance`** — C name: -; W32: 460; W64: 516; LP64: 516
- **`error_concealment`** — C name: -; W32: 464; W64: 520; LP64: 520
- **`debug`** — C name: -; W32: 468; W64: 524; LP64: 524
- **`err_recognition`** — C name: -; W32: 472; W64: 528; LP64: 528
- **`hwaccel`** — C name: -; W32: 476; W64: 536; LP64: 536
- **`hwaccel_context`** — C name: -; W32: 480; W64: 544; LP64: 544
- **`hw_frames_ctx`** — C name: -; W32: 484; W64: 552; LP64: 552
- **`hw_device_ctx`** — C name: -; W32: 488; W64: 560; LP64: 560
- **`hwaccel_flags`** — C name: -; W32: 492; W64: 568; LP64: 568
- **`extra_hw_frames`** — C name: -; W32: 496; W64: 572; LP64: 572
- **`error`** — C name: -; W32: 504; W64: 576; LP64: 576
- **`dct_algo`** — C name: -; W32: 568; W64: 640; LP64: 640
- **`idct_algo`** — C name: -; W32: 572; W64: 644; LP64: 644
- **`bits_per_coded_sample`** — C name: -; W32: 576; W64: 648; LP64: 648
- **`bits_per_raw_sample`** — C name: -; W32: 580; W64: 652; LP64: 652
- **`thread_count`** — C name: -; W32: 584; W64: 656; LP64: 656
- **`thread_type`** — C name: -; W32: 588; W64: 660; LP64: 660
- **`active_thread_type`** — C name: -; W32: 592; W64: 664; LP64: 664
- **`execute`** — C name: -; W32: 596; W64: 672; LP64: 672
- **`execute2`** — C name: -; W32: 600; W64: 680; LP64: 680
- **`profile`** — C name: -; W32: 604; W64: 688; LP64: 688
- **`level`** — C name: -; W32: 608; W64: 692; LP64: 692
- **`skip_loop_filter`** — C name: -; W32: 612; W64: 696; LP64: 696
- **`skip_idct`** — C name: -; W32: 616; W64: 700; LP64: 700
- **`skip_frame`** — C name: -; W32: 620; W64: 704; LP64: 704
- **`skip_alpha`** — C name: -; W32: 624; W64: 708; LP64: 708
- **`skip_top`** — C name: -; W32: 628; W64: 712; LP64: 712
- **`skip_bottom`** — C name: -; W32: 632; W64: 716; LP64: 716
- **`lowres`** — C name: -; W32: 636; W64: 720; LP64: 720
- **`codec_descriptor`** — C name: -; W32: 640; W64: 728; LP64: 728
- **`sub_charenc`** — C name: -; W32: 644; W64: 736; LP64: 736
- **`sub_charenc_mode`** — C name: -; W32: 648; W64: 744; LP64: 744
- **`subtitle_header_size`** — C name: -; W32: 652; W64: 748; LP64: 748
- **`subtitle_header`** — C name: -; W32: 656; W64: 752; LP64: 752
- **`dump_separator`** — C name: -; W32: 660; W64: 760; LP64: 760
- **`codec_whitelist`** — C name: -; W32: 664; W64: 768; LP64: 768
- **`coded_side_data`** — C name: -; W32: 668; W64: 776; LP64: 776
- **`nb_coded_side_data`** — C name: -; W32: 672; W64: 784; LP64: 784
- **`export_side_data`** — C name: -; W32: 676; W64: 788; LP64: 788
- **`max_pixels`** — C name: -; W32: 680; W64: 792; LP64: 792
- **`apply_cropping`** — C name: -; W32: 688; W64: 800; LP64: 800
- **`discard_damaged_percentage`** — C name: -; W32: 692; W64: 804; LP64: 804
- **`max_samples`** — C name: -; W32: 696; W64: 808; LP64: 808
- **`get_encode_buffer`** — C name: -; W32: 704; W64: 816; LP64: 816
- **`frame_num`** — C name: -; W32: 712; W64: 824; LP64: 824
- **`side_data_prefer_packet`** — C name: -; W32: 720; W64: 832; LP64: 832
- **`nb_side_data_prefer_packet`** — C name: -; W32: 724; W64: 840; LP64: 840
- **`decoded_side_data`** — C name: -; W32: 728; W64: 848; LP64: 848
- **`nb_decoded_side_data`** — C name: -; W32: 732; W64: 856; LP64: 856
- **`alpha_mode`** — C name: -; W32: 736; W64: 860; LP64: 860

### `TAVIOInterruptCB` (`struct AVIOInterruptCB`, 2 fields, sizeof W32 8 / W64 16 / LP64 16)

- **`callback`** — C name: -; W32: 0; W64: 0; LP64: 0
- **`opaque`** — C name: -; W32: 4; W64: 8; LP64: 8

### `TAVChapter` (`struct AVChapter`, 5 fields, sizeof W32 40 / W64 40 / LP64 40)

- **`id`** — C name: -; W32: 0; W64: 0; LP64: 0
- **`time_base`** — C name: -; W32: 8; W64: 8; LP64: 8
- **`start`** — C name: -; W32: 16; W64: 16; LP64: 16
- **`end_`** — C name: `end`; W32: 24; W64: 24; LP64: 24
- **`metadata`** — C name: -; W32: 32; W64: 32; LP64: 32

### `TAVStream` (`struct AVStream`, 18 fields, sizeof W32 184 / W64 216 / LP64 216)

- **`av_class`** — C name: -; W32: 0; W64: 0; LP64: 0
- **`index`** — C name: -; W32: 4; W64: 8; LP64: 8
- **`id`** — C name: -; W32: 8; W64: 12; LP64: 12
- **`codecpar`** — C name: -; W32: 12; W64: 16; LP64: 16
- **`priv_data`** — C name: -; W32: 16; W64: 24; LP64: 24
- **`time_base`** — C name: -; W32: 20; W64: 32; LP64: 32
- **`start_time`** — C name: -; W32: 32; W64: 40; LP64: 40
- **`duration`** — C name: -; W32: 40; W64: 48; LP64: 48
- **`nb_frames`** — C name: -; W32: 48; W64: 56; LP64: 56
- **`disposition`** — C name: -; W32: 56; W64: 64; LP64: 64
- **`discard`** — C name: -; W32: 60; W64: 68; LP64: 68
- **`sample_aspect_ratio`** — C name: -; W32: 64; W64: 72; LP64: 72
- **`metadata`** — C name: -; W32: 72; W64: 80; LP64: 80
- **`avg_frame_rate`** — C name: -; W32: 76; W64: 88; LP64: 88
- **`attached_pic`** — C name: -; W32: 88; W64: 96; LP64: 96
- **`event_flags`** — C name: -; W32: 168; W64: 200; LP64: 200
- **`r_frame_rate`** — C name: -; W32: 172; W64: 204; LP64: 204
- **`pts_wrap_bits`** — C name: -; W32: 180; W64: 212; LP64: 212

### `TAVInputFormat` (`struct AVInputFormat`, 7 fields, sizeof W32 28 / W64 56 / LP64 56)

- **`name`** — C name: -; W32: 0; W64: 0; LP64: 0
- **`long_name`** — C name: -; W32: 4; W64: 8; LP64: 8
- **`flags`** — C name: -; W32: 8; W64: 16; LP64: 16
- **`extensions`** — C name: -; W32: 12; W64: 24; LP64: 24
- **`codec_tag`** — C name: -; W32: 16; W64: 32; LP64: 32
- **`priv_class`** — C name: -; W32: 20; W64: 40; LP64: 40
- **`mime_type`** — C name: -; W32: 24; W64: 48; LP64: 48

### `TAVOutputFormat` (`struct AVOutputFormat`, 10 fields, sizeof W32 40 / W64 64 / LP64 64)

- **`name`** — C name: -; W32: 0; W64: 0; LP64: 0
- **`long_name`** — C name: -; W32: 4; W64: 8; LP64: 8
- **`mime_type`** — C name: -; W32: 8; W64: 16; LP64: 16
- **`extensions`** — C name: -; W32: 12; W64: 24; LP64: 24
- **`audio_codec`** — C name: -; W32: 16; W64: 32; LP64: 32
- **`video_codec`** — C name: -; W32: 20; W64: 36; LP64: 36
- **`subtitle_codec`** — C name: -; W32: 24; W64: 40; LP64: 40
- **`flags`** — C name: -; W32: 28; W64: 44; LP64: 44
- **`codec_tag`** — C name: -; W32: 32; W64: 48; LP64: 48
- **`priv_class`** — C name: -; W32: 36; W64: 56; LP64: 56

### `TAVFormatContext` (`struct AVFormatContext`, 75 fields, sizeof W32 368 / W64 480 / LP64 480)

- **`av_class`** — C name: -; W32: 0; W64: 0; LP64: 0
- **`iformat`** — C name: -; W32: 4; W64: 8; LP64: 8
- **`oformat`** — C name: -; W32: 8; W64: 16; LP64: 16
- **`priv_data`** — C name: -; W32: 12; W64: 24; LP64: 24
- **`pb`** — C name: -; W32: 16; W64: 32; LP64: 32
- **`ctx_flags`** — C name: -; W32: 20; W64: 40; LP64: 40
- **`nb_streams`** — C name: -; W32: 24; W64: 44; LP64: 44
- **`streams`** — C name: -; W32: 28; W64: 48; LP64: 48
- **`nb_stream_groups`** — C name: -; W32: 32; W64: 56; LP64: 56
- **`stream_groups`** — C name: -; W32: 36; W64: 64; LP64: 64
- **`nb_chapters`** — C name: -; W32: 40; W64: 72; LP64: 72
- **`chapters`** — C name: -; W32: 44; W64: 80; LP64: 80
- **`url`** — C name: -; W32: 48; W64: 88; LP64: 88
- **`start_time`** — C name: -; W32: 56; W64: 96; LP64: 96
- **`duration`** — C name: -; W32: 64; W64: 104; LP64: 104
- **`bit_rate`** — C name: -; W32: 72; W64: 112; LP64: 112
- **`packet_size`** — C name: -; W32: 80; W64: 120; LP64: 120
- **`max_delay`** — C name: -; W32: 84; W64: 124; LP64: 124
- **`flags`** — C name: -; W32: 88; W64: 128; LP64: 128
- **`probesize`** — C name: -; W32: 96; W64: 136; LP64: 136
- **`max_analyze_duration`** — C name: -; W32: 104; W64: 144; LP64: 144
- **`key`** — C name: -; W32: 112; W64: 152; LP64: 152
- **`keylen`** — C name: -; W32: 116; W64: 160; LP64: 160
- **`nb_programs`** — C name: -; W32: 120; W64: 164; LP64: 164
- **`programs`** — C name: -; W32: 124; W64: 168; LP64: 168
- **`video_codec_id`** — C name: -; W32: 128; W64: 176; LP64: 176
- **`audio_codec_id`** — C name: -; W32: 132; W64: 180; LP64: 180
- **`subtitle_codec_id`** — C name: -; W32: 136; W64: 184; LP64: 184
- **`data_codec_id`** — C name: -; W32: 140; W64: 188; LP64: 188
- **`metadata`** — C name: -; W32: 144; W64: 192; LP64: 192
- **`start_time_realtime`** — C name: -; W32: 152; W64: 200; LP64: 200
- **`fps_probe_size`** — C name: -; W32: 160; W64: 208; LP64: 208
- **`error_recognition`** — C name: -; W32: 164; W64: 212; LP64: 212
- **`interrupt_callback`** — C name: -; W32: 168; W64: 216; LP64: 216
- **`debug`** — C name: -; W32: 176; W64: 232; LP64: 232
- **`max_streams`** — C name: -; W32: 180; W64: 236; LP64: 236
- **`max_index_size`** — C name: -; W32: 184; W64: 240; LP64: 240
- **`max_picture_buffer`** — C name: -; W32: 188; W64: 244; LP64: 244
- **`max_interleave_delta`** — C name: -; W32: 192; W64: 248; LP64: 248
- **`max_ts_probe`** — C name: -; W32: 200; W64: 256; LP64: 256
- **`max_chunk_duration`** — C name: -; W32: 204; W64: 260; LP64: 260
- **`max_chunk_size`** — C name: -; W32: 208; W64: 264; LP64: 264
- **`max_probe_packets`** — C name: -; W32: 212; W64: 268; LP64: 268
- **`strict_std_compliance`** — C name: -; W32: 216; W64: 272; LP64: 272
- **`event_flags`** — C name: -; W32: 220; W64: 276; LP64: 276
- **`avoid_negative_ts`** — C name: -; W32: 224; W64: 280; LP64: 280
- **`audio_preload`** — C name: -; W32: 228; W64: 284; LP64: 284
- **`use_wallclock_as_timestamps`** — C name: -; W32: 232; W64: 288; LP64: 288
- **`skip_estimate_duration_from_pts`** — C name: -; W32: 236; W64: 292; LP64: 292
- **`avio_flags`** — C name: -; W32: 240; W64: 296; LP64: 296
- **`duration_estimation_method`** — C name: -; W32: 244; W64: 300; LP64: 300
- **`skip_initial_bytes`** — C name: -; W32: 248; W64: 304; LP64: 304
- **`correct_ts_overflow`** — C name: -; W32: 256; W64: 312; LP64: 312
- **`seek2any`** — C name: -; W32: 260; W64: 316; LP64: 316
- **`flush_packets`** — C name: -; W32: 264; W64: 320; LP64: 320
- **`probe_score`** — C name: -; W32: 268; W64: 324; LP64: 324
- **`format_probesize`** — C name: -; W32: 272; W64: 328; LP64: 328
- **`codec_whitelist`** — C name: -; W32: 276; W64: 336; LP64: 336
- **`format_whitelist`** — C name: -; W32: 280; W64: 344; LP64: 344
- **`protocol_whitelist`** — C name: -; W32: 284; W64: 352; LP64: 352
- **`protocol_blacklist`** — C name: -; W32: 288; W64: 360; LP64: 360
- **`io_repositioned`** — C name: -; W32: 292; W64: 368; LP64: 368
- **`video_codec`** — C name: -; W32: 296; W64: 376; LP64: 376
- **`audio_codec`** — C name: -; W32: 300; W64: 384; LP64: 384
- **`subtitle_codec`** — C name: -; W32: 304; W64: 392; LP64: 392
- **`data_codec`** — C name: -; W32: 308; W64: 400; LP64: 400
- **`metadata_header_padding`** — C name: -; W32: 312; W64: 408; LP64: 408
- **`opaque`** — C name: -; W32: 316; W64: 416; LP64: 416
- **`control_message_cb`** — C name: -; W32: 320; W64: 424; LP64: 424
- **`output_ts_offset`** — C name: -; W32: 328; W64: 432; LP64: 432
- **`dump_separator`** — C name: -; W32: 336; W64: 440; LP64: 440
- **`io_open`** — C name: -; W32: 340; W64: 448; LP64: 448
- **`io_close2`** — C name: -; W32: 344; W64: 456; LP64: 456
- **`duration_probesize`** — C name: -; W32: 352; W64: 464; LP64: 464
- **`name`** — C name: -; W32: 360; W64: 472; LP64: 472

### `TAVIOContext` (`struct AVIOContext`, 29 fields, sizeof W32 136 / W64 200 / LP64 208)

- **`av_class`** — C name: -; W32: 0; W64: 0; LP64: 0
- **`buffer`** — C name: -; W32: 4; W64: 8; LP64: 8
- **`buffer_size`** — C name: -; W32: 8; W64: 16; LP64: 16
- **`buf_ptr`** — C name: -; W32: 12; W64: 24; LP64: 24
- **`buf_end`** — C name: -; W32: 16; W64: 32; LP64: 32
- **`opaque`** — C name: -; W32: 20; W64: 40; LP64: 40
- **`read_packet`** — C name: -; W32: 24; W64: 48; LP64: 48
- **`write_packet`** — C name: -; W32: 28; W64: 56; LP64: 56
- **`seek`** — C name: -; W32: 32; W64: 64; LP64: 64
- **`pos`** — C name: -; W32: 40; W64: 72; LP64: 72
- **`eof_reached`** — C name: -; W32: 48; W64: 80; LP64: 80
- **`error`** — C name: -; W32: 52; W64: 84; LP64: 84
- **`write_flag`** — C name: -; W32: 56; W64: 88; LP64: 88
- **`max_packet_size`** — C name: -; W32: 60; W64: 92; LP64: 92
- **`min_packet_size`** — C name: -; W32: 64; W64: 96; LP64: 96
- **`checksum`** — C name: -; W32: 68; W64: 100; LP64: 104
- **`checksum_ptr`** — C name: -; W32: 72; W64: 104; LP64: 112
- **`update_checksum`** — C name: -; W32: 76; W64: 112; LP64: 120
- **`read_pause`** — C name: -; W32: 80; W64: 120; LP64: 128
- **`read_seek`** — C name: -; W32: 84; W64: 128; LP64: 136
- **`seekable`** — C name: -; W32: 88; W64: 136; LP64: 144
- **`direct`** — C name: -; W32: 92; W64: 140; LP64: 148
- **`protocol_whitelist`** — C name: -; W32: 96; W64: 144; LP64: 152
- **`protocol_blacklist`** — C name: -; W32: 100; W64: 152; LP64: 160
- **`write_data_type`** — C name: -; W32: 104; W64: 160; LP64: 168
- **`ignore_boundary_point`** — C name: -; W32: 108; W64: 168; LP64: 176
- **`buf_ptr_max`** — C name: -; W32: 112; W64: 176; LP64: 184
- **`bytes_read`** — C name: -; W32: 120; W64: 184; LP64: 192
- **`bytes_written`** — C name: -; W32: 128; W64: 192; LP64: 200

### `TAVDeviceInfo` (`struct AVDeviceInfo`, 4 fields, sizeof W32 16 / W64 32 / LP64 32)

- **`device_name`** — C name: -; W32: 0; W64: 0; LP64: 0
- **`device_description`** — C name: -; W32: 4; W64: 8; LP64: 8
- **`media_types`** — C name: -; W32: 8; W64: 16; LP64: 16
- **`nb_media_types`** — C name: -; W32: 12; W64: 24; LP64: 24

### `TAVDeviceInfoList` (`struct AVDeviceInfoList`, 3 fields, sizeof W32 12 / W64 16 / LP64 16)

- **`devices`** — C name: -; W32: 0; W64: 0; LP64: 0
- **`nb_devices`** — C name: -; W32: 4; W64: 8; LP64: 8
- **`default_device`** — C name: -; W32: 8; W64: 12; LP64: 12

### `TAVFilterInOut` (`struct AVFilterInOut`, 4 fields, sizeof W32 16 / W64 32 / LP64 32)

- **`name`** — C name: -; W32: 0; W64: 0; LP64: 0
- **`filter_ctx`** — C name: -; W32: 4; W64: 8; LP64: 8
- **`pad_idx`** — C name: -; W32: 8; W64: 16; LP64: 16
- **`next_`** — C name: `next`; W32: 12; W64: 24; LP64: 24

### `TAVHWDeviceContext` (`struct AVHWDeviceContext`, 5 fields, sizeof W32 20 / W64 40 / LP64 40)

- **`av_class`** — C name: -; W32: 0; W64: 0; LP64: 0
- **`type_`** — C name: `type`; W32: 4; W64: 8; LP64: 8
- **`hwctx`** — C name: -; W32: 8; W64: 16; LP64: 16
- **`free`** — C name: -; W32: 12; W64: 24; LP64: 24
- **`user_opaque`** — C name: -; W32: 16; W64: 32; LP64: 32

### `TAVHWFramesContext` (`struct AVHWFramesContext`, 12 fields, sizeof W32 48 / W64 80 / LP64 80)

- **`av_class`** — C name: -; W32: 0; W64: 0; LP64: 0
- **`device_ref`** — C name: -; W32: 4; W64: 8; LP64: 8
- **`device_ctx`** — C name: -; W32: 8; W64: 16; LP64: 16
- **`hwctx`** — C name: -; W32: 12; W64: 24; LP64: 24
- **`free`** — C name: -; W32: 16; W64: 32; LP64: 32
- **`user_opaque`** — C name: -; W32: 20; W64: 40; LP64: 40
- **`pool`** — C name: -; W32: 24; W64: 48; LP64: 48
- **`initial_pool_size`** — C name: -; W32: 28; W64: 56; LP64: 56
- **`format`** — C name: -; W32: 32; W64: 60; LP64: 60
- **`sw_format`** — C name: -; W32: 36; W64: 64; LP64: 64
- **`width`** — C name: -; W32: 40; W64: 68; LP64: 68
- **`height`** — C name: -; W32: 44; W64: 72; LP64: 72

### `TAVCodecHWConfig` (`struct AVCodecHWConfig`, 3 fields, sizeof W32 12 / W64 12 / LP64 12)

- **`pix_fmt`** — C name: -; W32: 0; W64: 0; LP64: 0
- **`methods`** — C name: -; W32: 4; W64: 4; LP64: 4
- **`device_type`** — C name: -; W32: 8; W64: 8; LP64: 8

## 9. Method and limits

* C layouts were produced with `clang -Xclang -fdump-record-layouts` from
  `<core-lib>\ffmpeg\downloads\headers` (FFmpeg 9.0.2 public headers; 143 of 145 files
  byte-identical to the n9.0.2 source tree, the two generated files being
  `libavutil/avconfig.h` and `libavutil/ffversion.h`).
* Pascal layouts were produced by compiling the real binding with FPC 3.2.2 and
  Delphi 13; every field was addressed with `@V.field`.
* The temporary probe and dump files lived in `<temp>\alignreport` and were
  removed after the report was written, per workspace rule.
* Runtime caveat: this proves layout/symbol compatibility only. Five targets
  (`winarm64`, `linux-arm64`, `linux-loongarch64`, `macos-arm64`, `android-arm64`)
  have not been executed on real hardware or an emulator; their 228/228 exported
  symbols are covered in `kb/84`. No layout or symbol mismatch is known on any
  target.

