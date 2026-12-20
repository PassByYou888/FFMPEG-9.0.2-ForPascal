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

| ABI class | Targets | Pointer | C `long` | Scalar notes |
| --- | --- | ---: | ---: | --- |
| Win64 / LLP64 | `win64`, `winarm64` | 8 | 4 | enums 4; Int64/Double 8-byte aligned |
| Win32 / ILP32 | `win32` | 4 | 4 | enums 4; Int64/Double 8-byte aligned |
| LP64 | `linux64`, `linux-arm64`, `linux-loongarch64`, `freebsd-x64`, `macos-x64`, `macos-arm64`, `android-arm64` | 8 | 8 | enums 4; Int64/Double/Pointer 8-byte aligned |

The seven LP64 targets have identical layouts for all 32 records (verified against
the per-target C dumps in the original audit); the table therefore shows one
`LP64` column. `win64` and `winarm64` are also identical. The only layout split
inside the 64-bit group is Windows vs LP64 at `AVIOContext.checksum`.

## 3. Verification matrix

| Target | C compiler layout dump | Pascal compiler probe | Field mismatches |
| --- | --- | --- | ---: |
| `win64` | `zig cc` 0.17.0, `x86_64-windows-gnu` (re-run 2026-12-18) | FPC 3.2.2 Win64 + Delphi 13 `dcc64` (both run) | 0 / 0 |
| `win32` | `zig cc` 0.17.0, `x86-windows-gnu` (re-run 2026-12-18) | Delphi 13 `dcc32` (run) | 0 |
| `linux64` | `zig cc` 0.17.0, `x86_64-linux-gnu` (re-run 2026-12-18) | C-layout comparison only | 0 |
| `linux-arm64` | `zig cc` 0.17.0, `aarch64-linux-gnu` (original audit) | C-layout comparison only | 0 |
| `linux-loongarch64` | `zig cc` 0.17.0, `loongarch64-linux-gnu` (original audit) | C-layout comparison only | 0 |
| `freebsd-x64` | `zig cc` 0.17.0, `x86_64-freebsd` (original audit) | C-layout comparison only | 0 |
| `macos-x64` | `zig cc` 0.17.0, `x86_64-macos.10.13` (original audit) | C-layout comparison only | 0 |
| `macos-arm64` | `zig cc` 0.17.0, `aarch64-macos.11.0` (original audit) | C-layout comparison only | 0 |
| `android-arm64` | Android NDK r27c clang, `aarch64-linux-android21` (original audit) | C-layout comparison only | 0 |
| `winarm64` | `zig cc` 0.17.0, `aarch64-windows-gnu` (original audit) | shares Win64 ABI class | 0 |

For `win64`/`win32`, the re-run compared the real Pascal compiler output against
the C compiler dump: 32 records, 491 fields, 0 differences each. FPC Win64 and
Delphi Win64 output were byte-identical (523 probe lines: 32 `REC` + 491 `FIELD`).

## 4. Record-level sizeof and alignment (all 32 records)

Columns: `align` = `win32 / win64+winarm64 / LP64`; sizes in bytes.

| # | Pascal record | C struct | Fields | align (W32/W64/LP64) | sizeof W32 | sizeof W64/ARM64 | sizeof LP64 |
| ---: | --- | --- | ---: | --- | ---: | ---: | ---: |
| 1 | `TAVRational` | `AVRational` | 2 | 4 / 4 / 4 | 8 | 8 | 8 |
| 2 | `TAVBufferRef` | `AVBufferRef` | 3 | 4 / 8 / 8 | 12 | 24 | 24 |
| 3 | `TAVDictionaryEntry` | `AVDictionaryEntry` | 2 | 4 / 8 / 8 | 8 | 16 | 16 |
| 4 | `TAVOption` | `AVOption` | 9 | 8 / 8 / 8 | 48 | 64 | 64 |
| 5 | `TAVClass` | `AVClass` | 12 | 4 / 8 / 8 | 48 | 80 | 80 |
| 6 | `TAVChannelCustom` | `AVChannelCustom` | 3 | 4 / 8 / 8 | 24 | 32 | 32 |
| 7 | `TAVChannelLayout` | `AVChannelLayout` | 4 | 8 / 8 / 8 | 24 | 24 | 24 |
| 8 | `TAVComponentDescriptor` | `AVComponentDescriptor` | 5 | 4 / 4 / 4 | 20 | 20 | 20 |
| 9 | `TAVPixFmtDescriptor` | `AVPixFmtDescriptor` | 7 | 8 / 8 / 8 | 104 | 112 | 112 |
| 10 | `TAVFrameSideData` | `AVFrameSideData` | 5 | 4 / 8 / 8 | 20 | 40 | 40 |
| 11 | `TAVFrame` | `AVFrame` | 40 | 8 / 8 / 8 | 296 | 424 | 424 |
| 12 | `TRcOverride` | `RcOverride` | 4 | 4 / 4 / 4 | 16 | 16 | 16 |
| 13 | `TAVProfile` | `AVProfile` | 2 | 4 / 8 / 8 | 8 | 16 | 16 |
| 14 | `TAVCodecDescriptor` | `AVCodecDescriptor` | 7 | 4 / 8 / 8 | 28 | 48 | 48 |
| 15 | `TAVCodec` | `AVCodec` | 9 | 4 / 8 / 8 | 36 | 56 | 56 |
| 16 | `TAVPacketSideData` | `AVPacketSideData` | 3 | 4 / 8 / 8 | 12 | 24 | 24 |
| 17 | `TAVPacket` | `AVPacket` | 14 | 8 / 8 / 8 | 80 | 104 | 104 |
| 18 | `TAVCodecParameters` | `AVCodecParameters` | 32 | 8 / 8 / 8 | 168 | 184 | 184 |
| 19 | `TAVCodecContext` | `AVCodecContext` | 151 | 8 / 8 / 8 | 744 | 864 | 864 |
| 20 | `TAVIOInterruptCB` | `AVIOInterruptCB` | 2 | 4 / 8 / 8 | 8 | 16 | 16 |
| 21 | `TAVChapter` | `AVChapter` | 5 | 8 / 8 / 8 | 40 | 40 | 40 |
| 22 | `TAVStream` | `AVStream` | 18 | 8 / 8 / 8 | 184 | 216 | 216 |
| 23 | `TAVInputFormat` | `AVInputFormat` | 7 | 4 / 8 / 8 | 28 | 56 | 56 |
| 24 | `TAVOutputFormat` | `AVOutputFormat` | 10 | 4 / 8 / 8 | 40 | 64 | 64 |
| 25 | `TAVFormatContext` | `AVFormatContext` | 75 | 8 / 8 / 8 | 368 | 480 | 480 |
| 26 | `TAVIOContext` | `AVIOContext` | 29 | 8 / 8 / 8 | 136 | 200 | 208 |
| 27 | `TAVDeviceInfo` | `AVDeviceInfo` | 4 | 4 / 8 / 8 | 16 | 32 | 32 |
| 28 | `TAVDeviceInfoList` | `AVDeviceInfoList` | 3 | 4 / 8 / 8 | 12 | 16 | 16 |
| 29 | `TAVFilterInOut` | `AVFilterInOut` | 4 | 4 / 8 / 8 | 16 | 32 | 32 |
| 30 | `TAVHWDeviceContext` | `AVHWDeviceContext` | 5 | 4 / 8 / 8 | 20 | 40 | 40 |
| 31 | `TAVHWFramesContext` | `AVHWFramesContext` | 12 | 4 / 8 / 8 | 48 | 80 | 80 |
| 32 | `TAVCodecHWConfig` | `AVCodecHWConfig` | 3 | 4 / 4 / 4 | 12 | 12 | 12 |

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

| # | Field | Win32 | Win64/winarm64 | LP64 | LP64 - Win64 |
| ---: | --- | ---: | ---: | ---: | ---: |
| 1 | `av_class` | 0 | 0 | 0 | +0 |
| 2 | `buffer` | 4 | 8 | 8 | +0 |
| 3 | `buffer_size` | 8 | 16 | 16 | +0 |
| 4 | `buf_ptr` | 12 | 24 | 24 | +0 |
| 5 | `buf_end` | 16 | 32 | 32 | +0 |
| 6 | `opaque` | 20 | 40 | 40 | +0 |
| 7 | `read_packet` | 24 | 48 | 48 | +0 |
| 8 | `write_packet` | 28 | 56 | 56 | +0 |
| 9 | `seek` | 32 | 64 | 64 | +0 |
| 10 | `pos` | 40 | 72 | 72 | +0 |
| 11 | `eof_reached` | 48 | 80 | 80 | +0 |
| 12 | `error` | 52 | 84 | 84 | +0 |
| 13 | `write_flag` | 56 | 88 | 88 | +0 |
| 14 | `max_packet_size` | 60 | 92 | 92 | +0 |
| 15 | `min_packet_size` | 64 | 96 | 96 | +0 |
| 16 | `checksum` | 68 | 100 | 104 | +4 |
| 17 | `checksum_ptr` | 72 | 104 | 112 | +8 |
| 18 | `update_checksum` | 76 | 112 | 120 | +8 |
| 19 | `read_pause` | 80 | 120 | 128 | +8 |
| 20 | `read_seek` | 84 | 128 | 136 | +8 |
| 21 | `seekable` | 88 | 136 | 144 | +8 |
| 22 | `direct` | 92 | 140 | 148 | +8 |
| 23 | `protocol_whitelist` | 96 | 144 | 152 | +8 |
| 24 | `protocol_blacklist` | 100 | 152 | 160 | +8 |
| 25 | `write_data_type` | 104 | 160 | 168 | +8 |
| 26 | `ignore_boundary_point` | 108 | 168 | 176 | +8 |
| 27 | `buf_ptr_max` | 112 | 176 | 184 | +8 |
| 28 | `bytes_read` | 120 | 184 | 192 | +8 |
| 29 | `bytes_written` | 128 | 192 | 200 | +8 |
| | **sizeof / align** | **136 / 8** | **200 / 8** | **208 / 8** | **+8** |

### 5.2 Records whose size changes on win32

Win32 has 4-byte pointers; all 64-bit targets have 8-byte pointers. The records
below change `sizeof` between `win32` and the 64-bit ABI classes.

Unchanged-size records (6): `TAVRational` (8), `TAVChannelLayout` (24), `TAVComponentDescriptor` (20), `TRcOverride` (16), `TAVChapter` (40), `TAVCodecHWConfig` (12).

| Pascal record | sizeof W32 | sizeof W64/ARM64 | 64-bit - W32 |
| --- | ---: | ---: | ---: |
| `TAVBufferRef` | 12 | 24 | +12 |
| `TAVDictionaryEntry` | 8 | 16 | +8 |
| `TAVOption` | 48 | 64 | +16 |
| `TAVClass` | 48 | 80 | +32 |
| `TAVChannelCustom` | 24 | 32 | +8 |
| `TAVPixFmtDescriptor` | 104 | 112 | +8 |
| `TAVFrameSideData` | 20 | 40 | +20 |
| `TAVFrame` | 296 | 424 | +128 |
| `TAVProfile` | 8 | 16 | +8 |
| `TAVCodecDescriptor` | 28 | 48 | +20 |
| `TAVCodec` | 36 | 56 | +20 |
| `TAVPacketSideData` | 12 | 24 | +12 |
| `TAVPacket` | 80 | 104 | +24 |
| `TAVCodecParameters` | 168 | 184 | +16 |
| `TAVCodecContext` | 744 | 864 | +120 |
| `TAVIOInterruptCB` | 8 | 16 | +8 |
| `TAVStream` | 184 | 216 | +32 |
| `TAVInputFormat` | 28 | 56 | +28 |
| `TAVOutputFormat` | 40 | 64 | +24 |
| `TAVFormatContext` | 368 | 480 | +112 |
| `TAVIOContext` | 136 | 200 | +64 |
| `TAVDeviceInfo` | 16 | 32 | +16 |
| `TAVDeviceInfoList` | 12 | 16 | +4 |
| `TAVFilterInOut` | 16 | 32 | +16 |
| `TAVHWDeviceContext` | 20 | 40 | +20 |
| `TAVHWFramesContext` | 48 | 80 | +32 |

Alignment on win32 is 4 for records that contain only 4-byte scalars and
pointers, and 8 where Int64/Double fields force 8-byte alignment; exact values
for every record are in section 4.

## 6. Pascal compiler probe validation

A probe using the real `Z.FFMPEG.pas` unit printed `SizeOf`, alignment and the
offset of every field (`NativeUInt(@V.field) - NativeUInt(@V)`), then the output
was compared with the C dump of the same target:

| Compiler | Target | Records | Fields | sizeof/align mismatches | Field offset mismatches |
| --- | --- | ---: | ---: | ---: | ---: |
| FPC 3.2.2 (`ppcx64`) | Win64 | 32 | 491 | 0 | 0 |
| Delphi 13 (37.0) `dcc64` | Win64 | 32 | 491 | 0 | 0 |
| Delphi 13 (37.0) `dcc32` | Win32 | 32 | 491 | 0 | 0 |

The FPC Win64 and Delphi Win64 probe outputs were identical line-for-line. The
seven LP64 targets were not run through a Pascal compiler on this machine (no
target SDK/RTL setup); their offsets in this document come from the C compiler
dumps of FFmpeg 9.0.2 headers, and the binding declarations were checked against
those dumps by type model (`TCLong = NativeUInt` on non-Windows, 4-byte enums,
C record packing).

## 7. Field name mapping (Pascal vs C)

All fields are identical except Pascal keyword/name adaptations:

| Pascal field | C field | Records |
| --- | --- | --- |
| `type_` | `type` | `TAVCodecDescriptor`, `TAVCodec`, `TAVFrameSideData`, `TAVPacketSideData`, `TAVHWDeviceContext` |
| `opt_type` | `type` | `TAVOption` |
| `unit_` | `unit` | `TAVOption` |
| `end_` | `end` | `TAVChapter` |
| `next_` | `next` | `TAVFilterInOut` |

Record names follow `T` + C struct name (`TAVFrame` = `struct AVFrame`), with
`TRcOverride` = `struct RcOverride`.

## 8. Complete field offset tables (491 fields)

Offsets in bytes from the start of the record. `LP64 - W64` is `0` for every
field in every record except `TAVIOContext.checksum` and the fields that follow
it (see 5.1).

### `TAVRational` (`struct AVRational`, 2 fields, sizeof W32 8 / W64 8 / LP64 8)

| Field | C name | W32 | W64 | LP64 |
| --- | --- | ---: | ---: | ---: |
| `num` | - | 0 | 0 | 0 |
| `den` | - | 4 | 4 | 4 |

### `TAVBufferRef` (`struct AVBufferRef`, 3 fields, sizeof W32 12 / W64 24 / LP64 24)

| Field | C name | W32 | W64 | LP64 |
| --- | --- | ---: | ---: | ---: |
| `buffer` | - | 0 | 0 | 0 |
| `data` | - | 4 | 8 | 8 |
| `size` | - | 8 | 16 | 16 |

### `TAVDictionaryEntry` (`struct AVDictionaryEntry`, 2 fields, sizeof W32 8 / W64 16 / LP64 16)

| Field | C name | W32 | W64 | LP64 |
| --- | --- | ---: | ---: | ---: |
| `key` | - | 0 | 0 | 0 |
| `value` | - | 4 | 8 | 8 |

### `TAVOption` (`struct AVOption`, 9 fields, sizeof W32 48 / W64 64 / LP64 64)

| Field | C name | W32 | W64 | LP64 |
| --- | --- | ---: | ---: | ---: |
| `name` | - | 0 | 0 | 0 |
| `help` | - | 4 | 8 | 8 |
| `offset` | - | 8 | 16 | 16 |
| `opt_type` | `type` | 12 | 20 | 20 |
| `default_val` | - | 16 | 24 | 24 |
| `min` | - | 24 | 32 | 32 |
| `max` | - | 32 | 40 | 40 |
| `flags` | - | 40 | 48 | 48 |
| `unit_` | `unit` | 44 | 56 | 56 |

### `TAVClass` (`struct AVClass`, 12 fields, sizeof W32 48 / W64 80 / LP64 80)

| Field | C name | W32 | W64 | LP64 |
| --- | --- | ---: | ---: | ---: |
| `class_name` | - | 0 | 0 | 0 |
| `item_name` | - | 4 | 8 | 8 |
| `option` | - | 8 | 16 | 16 |
| `version` | - | 12 | 24 | 24 |
| `log_level_offset_offset` | - | 16 | 28 | 28 |
| `parent_log_context_offset` | - | 20 | 32 | 32 |
| `category` | - | 24 | 36 | 36 |
| `get_category` | - | 28 | 40 | 40 |
| `query_ranges` | - | 32 | 48 | 48 |
| `child_next` | - | 36 | 56 | 56 |
| `child_class_iterate` | - | 40 | 64 | 64 |
| `state_flags_offset` | - | 44 | 72 | 72 |

### `TAVChannelCustom` (`struct AVChannelCustom`, 3 fields, sizeof W32 24 / W64 32 / LP64 32)

| Field | C name | W32 | W64 | LP64 |
| --- | --- | ---: | ---: | ---: |
| `id` | - | 0 | 0 | 0 |
| `name` | - | 4 | 4 | 4 |
| `opaque` | - | 20 | 24 | 24 |

### `TAVChannelLayout` (`struct AVChannelLayout`, 4 fields, sizeof W32 24 / W64 24 / LP64 24)

| Field | C name | W32 | W64 | LP64 |
| --- | --- | ---: | ---: | ---: |
| `order` | - | 0 | 0 | 0 |
| `nb_channels` | - | 4 | 4 | 4 |
| `u` | - | 8 | 8 | 8 |
| `opaque` | - | 16 | 16 | 16 |

### `TAVComponentDescriptor` (`struct AVComponentDescriptor`, 5 fields, sizeof W32 20 / W64 20 / LP64 20)

| Field | C name | W32 | W64 | LP64 |
| --- | --- | ---: | ---: | ---: |
| `plane` | - | 0 | 0 | 0 |
| `step` | - | 4 | 4 | 4 |
| `offset` | - | 8 | 8 | 8 |
| `shift` | - | 12 | 12 | 12 |
| `depth` | - | 16 | 16 | 16 |

### `TAVPixFmtDescriptor` (`struct AVPixFmtDescriptor`, 7 fields, sizeof W32 104 / W64 112 / LP64 112)

| Field | C name | W32 | W64 | LP64 |
| --- | --- | ---: | ---: | ---: |
| `name` | - | 0 | 0 | 0 |
| `nb_components` | - | 4 | 8 | 8 |
| `log2_chroma_w` | - | 5 | 9 | 9 |
| `log2_chroma_h` | - | 6 | 10 | 10 |
| `flags` | - | 8 | 16 | 16 |
| `comp` | - | 16 | 24 | 24 |
| `alias` | - | 96 | 104 | 104 |

### `TAVFrameSideData` (`struct AVFrameSideData`, 5 fields, sizeof W32 20 / W64 40 / LP64 40)

| Field | C name | W32 | W64 | LP64 |
| --- | --- | ---: | ---: | ---: |
| `type_` | `type` | 0 | 0 | 0 |
| `data` | - | 4 | 8 | 8 |
| `size` | - | 8 | 16 | 16 |
| `metadata` | - | 12 | 24 | 24 |
| `buf` | - | 16 | 32 | 32 |

### `TAVFrame` (`struct AVFrame`, 40 fields, sizeof W32 296 / W64 424 / LP64 424)

| Field | C name | W32 | W64 | LP64 |
| --- | --- | ---: | ---: | ---: |
| `data` | - | 0 | 0 | 0 |
| `linesize` | - | 32 | 64 | 64 |
| `extended_data` | - | 64 | 96 | 96 |
| `width` | - | 68 | 104 | 104 |
| `height` | - | 72 | 108 | 108 |
| `nb_samples` | - | 76 | 112 | 112 |
| `format` | - | 80 | 116 | 116 |
| `pict_type` | - | 84 | 120 | 120 |
| `sample_aspect_ratio` | - | 88 | 124 | 124 |
| `pts` | - | 96 | 136 | 136 |
| `pkt_dts` | - | 104 | 144 | 144 |
| `time_base` | - | 112 | 152 | 152 |
| `quality` | - | 120 | 160 | 160 |
| `opaque` | - | 124 | 168 | 168 |
| `repeat_pict` | - | 128 | 176 | 176 |
| `sample_rate` | - | 132 | 180 | 180 |
| `buf` | - | 136 | 184 | 184 |
| `extended_buf` | - | 168 | 248 | 248 |
| `nb_extended_buf` | - | 172 | 256 | 256 |
| `side_data` | - | 176 | 264 | 264 |
| `nb_side_data` | - | 180 | 272 | 272 |
| `flags` | - | 184 | 276 | 276 |
| `color_range` | - | 188 | 280 | 280 |
| `color_primaries` | - | 192 | 284 | 284 |
| `color_trc` | - | 196 | 288 | 288 |
| `colorspace` | - | 200 | 292 | 292 |
| `chroma_location` | - | 204 | 296 | 296 |
| `best_effort_timestamp` | - | 208 | 304 | 304 |
| `metadata` | - | 216 | 312 | 312 |
| `decode_error_flags` | - | 220 | 320 | 320 |
| `hw_frames_ctx` | - | 224 | 328 | 328 |
| `opaque_ref` | - | 228 | 336 | 336 |
| `crop_top` | - | 232 | 344 | 344 |
| `crop_bottom` | - | 236 | 352 | 352 |
| `crop_left` | - | 240 | 360 | 360 |
| `crop_right` | - | 244 | 368 | 368 |
| `private_ref` | - | 248 | 376 | 376 |
| `ch_layout` | - | 256 | 384 | 384 |
| `duration` | - | 280 | 408 | 408 |
| `alpha_mode` | - | 288 | 416 | 416 |

### `TRcOverride` (`struct RcOverride`, 4 fields, sizeof W32 16 / W64 16 / LP64 16)

| Field | C name | W32 | W64 | LP64 |
| --- | --- | ---: | ---: | ---: |
| `start_frame` | - | 0 | 0 | 0 |
| `end_frame` | - | 4 | 4 | 4 |
| `qscale` | - | 8 | 8 | 8 |
| `quality_factor` | - | 12 | 12 | 12 |

### `TAVProfile` (`struct AVProfile`, 2 fields, sizeof W32 8 / W64 16 / LP64 16)

| Field | C name | W32 | W64 | LP64 |
| --- | --- | ---: | ---: | ---: |
| `profile` | - | 0 | 0 | 0 |
| `name` | - | 4 | 8 | 8 |

### `TAVCodecDescriptor` (`struct AVCodecDescriptor`, 7 fields, sizeof W32 28 / W64 48 / LP64 48)

| Field | C name | W32 | W64 | LP64 |
| --- | --- | ---: | ---: | ---: |
| `id` | - | 0 | 0 | 0 |
| `type_` | `type` | 4 | 4 | 4 |
| `name` | - | 8 | 8 | 8 |
| `long_name` | - | 12 | 16 | 16 |
| `props` | - | 16 | 24 | 24 |
| `mime_types` | - | 20 | 32 | 32 |
| `profiles` | - | 24 | 40 | 40 |

### `TAVCodec` (`struct AVCodec`, 9 fields, sizeof W32 36 / W64 56 / LP64 56)

| Field | C name | W32 | W64 | LP64 |
| --- | --- | ---: | ---: | ---: |
| `name` | - | 0 | 0 | 0 |
| `long_name` | - | 4 | 8 | 8 |
| `type_` | `type` | 8 | 16 | 16 |
| `id` | - | 12 | 20 | 20 |
| `capabilities` | - | 16 | 24 | 24 |
| `max_lowres` | - | 20 | 28 | 28 |
| `priv_class` | - | 24 | 32 | 32 |
| `profiles` | - | 28 | 40 | 40 |
| `wrapper_name` | - | 32 | 48 | 48 |

### `TAVPacketSideData` (`struct AVPacketSideData`, 3 fields, sizeof W32 12 / W64 24 / LP64 24)

| Field | C name | W32 | W64 | LP64 |
| --- | --- | ---: | ---: | ---: |
| `data` | - | 0 | 0 | 0 |
| `size` | - | 4 | 8 | 8 |
| `type_` | `type` | 8 | 16 | 16 |

### `TAVPacket` (`struct AVPacket`, 14 fields, sizeof W32 80 / W64 104 / LP64 104)

| Field | C name | W32 | W64 | LP64 |
| --- | --- | ---: | ---: | ---: |
| `buf` | - | 0 | 0 | 0 |
| `pts` | - | 8 | 8 | 8 |
| `dts` | - | 16 | 16 | 16 |
| `data` | - | 24 | 24 | 24 |
| `size` | - | 28 | 32 | 32 |
| `stream_index` | - | 32 | 36 | 36 |
| `flags` | - | 36 | 40 | 40 |
| `side_data` | - | 40 | 48 | 48 |
| `side_data_elems` | - | 44 | 56 | 56 |
| `duration` | - | 48 | 64 | 64 |
| `pos` | - | 56 | 72 | 72 |
| `opaque` | - | 64 | 80 | 80 |
| `opaque_ref` | - | 68 | 88 | 88 |
| `time_base` | - | 72 | 96 | 96 |

### `TAVCodecParameters` (`struct AVCodecParameters`, 32 fields, sizeof W32 168 / W64 184 / LP64 184)

| Field | C name | W32 | W64 | LP64 |
| --- | --- | ---: | ---: | ---: |
| `codec_type` | - | 0 | 0 | 0 |
| `codec_id` | - | 4 | 4 | 4 |
| `codec_tag` | - | 8 | 8 | 8 |
| `extradata` | - | 12 | 16 | 16 |
| `extradata_size` | - | 16 | 24 | 24 |
| `coded_side_data` | - | 20 | 32 | 32 |
| `nb_coded_side_data` | - | 24 | 40 | 40 |
| `format` | - | 28 | 44 | 44 |
| `bit_rate` | - | 32 | 48 | 48 |
| `bits_per_coded_sample` | - | 40 | 56 | 56 |
| `bits_per_raw_sample` | - | 44 | 60 | 60 |
| `profile` | - | 48 | 64 | 64 |
| `level` | - | 52 | 68 | 68 |
| `width` | - | 56 | 72 | 72 |
| `height` | - | 60 | 76 | 76 |
| `sample_aspect_ratio` | - | 64 | 80 | 80 |
| `framerate` | - | 72 | 88 | 88 |
| `field_order` | - | 80 | 96 | 96 |
| `color_range` | - | 84 | 100 | 100 |
| `color_primaries` | - | 88 | 104 | 104 |
| `color_trc` | - | 92 | 108 | 108 |
| `color_space` | - | 96 | 112 | 112 |
| `chroma_location` | - | 100 | 116 | 116 |
| `video_delay` | - | 104 | 120 | 120 |
| `ch_layout` | - | 112 | 128 | 128 |
| `sample_rate` | - | 136 | 152 | 152 |
| `block_align` | - | 140 | 156 | 156 |
| `frame_size` | - | 144 | 160 | 160 |
| `initial_padding` | - | 148 | 164 | 164 |
| `trailing_padding` | - | 152 | 168 | 168 |
| `seek_preroll` | - | 156 | 172 | 172 |
| `alpha_mode` | - | 160 | 176 | 176 |

### `TAVCodecContext` (`struct AVCodecContext`, 151 fields, sizeof W32 744 / W64 864 / LP64 864)

| Field | C name | W32 | W64 | LP64 |
| --- | --- | ---: | ---: | ---: |
| `av_class` | - | 0 | 0 | 0 |
| `log_level_offset` | - | 4 | 8 | 8 |
| `codec_type` | - | 8 | 12 | 12 |
| `codec` | - | 12 | 16 | 16 |
| `codec_id` | - | 16 | 24 | 24 |
| `codec_tag` | - | 20 | 28 | 28 |
| `priv_data` | - | 24 | 32 | 32 |
| `internal` | - | 28 | 40 | 40 |
| `opaque` | - | 32 | 48 | 48 |
| `bit_rate` | - | 40 | 56 | 56 |
| `flags` | - | 48 | 64 | 64 |
| `flags2` | - | 52 | 68 | 68 |
| `extradata` | - | 56 | 72 | 72 |
| `extradata_size` | - | 60 | 80 | 80 |
| `time_base` | - | 64 | 84 | 84 |
| `pkt_timebase` | - | 72 | 92 | 92 |
| `framerate` | - | 80 | 100 | 100 |
| `delay` | - | 88 | 108 | 108 |
| `width` | - | 92 | 112 | 112 |
| `height` | - | 96 | 116 | 116 |
| `coded_width` | - | 100 | 120 | 120 |
| `coded_height` | - | 104 | 124 | 124 |
| `sample_aspect_ratio` | - | 108 | 128 | 128 |
| `pix_fmt` | - | 116 | 136 | 136 |
| `sw_pix_fmt` | - | 120 | 140 | 140 |
| `color_primaries` | - | 124 | 144 | 144 |
| `color_trc` | - | 128 | 148 | 148 |
| `colorspace` | - | 132 | 152 | 152 |
| `color_range` | - | 136 | 156 | 156 |
| `chroma_sample_location` | - | 140 | 160 | 160 |
| `field_order` | - | 144 | 164 | 164 |
| `refs` | - | 148 | 168 | 168 |
| `has_b_frames` | - | 152 | 172 | 172 |
| `slice_flags` | - | 156 | 176 | 176 |
| `draw_horiz_band` | - | 160 | 184 | 184 |
| `get_format` | - | 164 | 192 | 192 |
| `max_b_frames` | - | 168 | 200 | 200 |
| `b_quant_factor` | - | 172 | 204 | 204 |
| `b_quant_offset` | - | 176 | 208 | 208 |
| `i_quant_factor` | - | 180 | 212 | 212 |
| `i_quant_offset` | - | 184 | 216 | 216 |
| `lumi_masking` | - | 188 | 220 | 220 |
| `temporal_cplx_masking` | - | 192 | 224 | 224 |
| `spatial_cplx_masking` | - | 196 | 228 | 228 |
| `p_masking` | - | 200 | 232 | 232 |
| `dark_masking` | - | 204 | 236 | 236 |
| `nsse_weight` | - | 208 | 240 | 240 |
| `me_cmp` | - | 212 | 244 | 244 |
| `me_sub_cmp` | - | 216 | 248 | 248 |
| `mb_cmp` | - | 220 | 252 | 252 |
| `ildct_cmp` | - | 224 | 256 | 256 |
| `dia_size` | - | 228 | 260 | 260 |
| `last_predictor_count` | - | 232 | 264 | 264 |
| `me_pre_cmp` | - | 236 | 268 | 268 |
| `pre_dia_size` | - | 240 | 272 | 272 |
| `me_subpel_quality` | - | 244 | 276 | 276 |
| `me_range` | - | 248 | 280 | 280 |
| `mb_decision` | - | 252 | 284 | 284 |
| `intra_matrix` | - | 256 | 288 | 288 |
| `inter_matrix` | - | 260 | 296 | 296 |
| `chroma_intra_matrix` | - | 264 | 304 | 304 |
| `intra_dc_precision` | - | 268 | 312 | 312 |
| `mb_lmin` | - | 272 | 316 | 316 |
| `mb_lmax` | - | 276 | 320 | 320 |
| `bidir_refine` | - | 280 | 324 | 324 |
| `keyint_min` | - | 284 | 328 | 328 |
| `gop_size` | - | 288 | 332 | 332 |
| `mv0_threshold` | - | 292 | 336 | 336 |
| `slices` | - | 296 | 340 | 340 |
| `sample_rate` | - | 300 | 344 | 344 |
| `sample_fmt` | - | 304 | 348 | 348 |
| `ch_layout` | - | 312 | 352 | 352 |
| `frame_size` | - | 336 | 376 | 376 |
| `block_align` | - | 340 | 380 | 380 |
| `cutoff` | - | 344 | 384 | 384 |
| `audio_service_type` | - | 348 | 388 | 388 |
| `request_sample_fmt` | - | 352 | 392 | 392 |
| `initial_padding` | - | 356 | 396 | 396 |
| `trailing_padding` | - | 360 | 400 | 400 |
| `seek_preroll` | - | 364 | 404 | 404 |
| `get_buffer2` | - | 368 | 408 | 408 |
| `bit_rate_tolerance` | - | 372 | 416 | 416 |
| `global_quality` | - | 376 | 420 | 420 |
| `compression_level` | - | 380 | 424 | 424 |
| `qcompress` | - | 384 | 428 | 428 |
| `qblur` | - | 388 | 432 | 432 |
| `qmin` | - | 392 | 436 | 436 |
| `qmax` | - | 396 | 440 | 440 |
| `max_qdiff` | - | 400 | 444 | 444 |
| `rc_buffer_size` | - | 404 | 448 | 448 |
| `rc_override_count` | - | 408 | 452 | 452 |
| `rc_override` | - | 412 | 456 | 456 |
| `rc_max_rate` | - | 416 | 464 | 464 |
| `rc_min_rate` | - | 424 | 472 | 472 |
| `rc_max_available_vbv_use` | - | 432 | 480 | 480 |
| `rc_min_vbv_overflow_use` | - | 436 | 484 | 484 |
| `rc_initial_buffer_occupancy` | - | 440 | 488 | 488 |
| `trellis` | - | 444 | 492 | 492 |
| `stats_out` | - | 448 | 496 | 496 |
| `stats_in` | - | 452 | 504 | 504 |
| `workaround_bugs` | - | 456 | 512 | 512 |
| `strict_std_compliance` | - | 460 | 516 | 516 |
| `error_concealment` | - | 464 | 520 | 520 |
| `debug` | - | 468 | 524 | 524 |
| `err_recognition` | - | 472 | 528 | 528 |
| `hwaccel` | - | 476 | 536 | 536 |
| `hwaccel_context` | - | 480 | 544 | 544 |
| `hw_frames_ctx` | - | 484 | 552 | 552 |
| `hw_device_ctx` | - | 488 | 560 | 560 |
| `hwaccel_flags` | - | 492 | 568 | 568 |
| `extra_hw_frames` | - | 496 | 572 | 572 |
| `error` | - | 504 | 576 | 576 |
| `dct_algo` | - | 568 | 640 | 640 |
| `idct_algo` | - | 572 | 644 | 644 |
| `bits_per_coded_sample` | - | 576 | 648 | 648 |
| `bits_per_raw_sample` | - | 580 | 652 | 652 |
| `thread_count` | - | 584 | 656 | 656 |
| `thread_type` | - | 588 | 660 | 660 |
| `active_thread_type` | - | 592 | 664 | 664 |
| `execute` | - | 596 | 672 | 672 |
| `execute2` | - | 600 | 680 | 680 |
| `profile` | - | 604 | 688 | 688 |
| `level` | - | 608 | 692 | 692 |
| `skip_loop_filter` | - | 612 | 696 | 696 |
| `skip_idct` | - | 616 | 700 | 700 |
| `skip_frame` | - | 620 | 704 | 704 |
| `skip_alpha` | - | 624 | 708 | 708 |
| `skip_top` | - | 628 | 712 | 712 |
| `skip_bottom` | - | 632 | 716 | 716 |
| `lowres` | - | 636 | 720 | 720 |
| `codec_descriptor` | - | 640 | 728 | 728 |
| `sub_charenc` | - | 644 | 736 | 736 |
| `sub_charenc_mode` | - | 648 | 744 | 744 |
| `subtitle_header_size` | - | 652 | 748 | 748 |
| `subtitle_header` | - | 656 | 752 | 752 |
| `dump_separator` | - | 660 | 760 | 760 |
| `codec_whitelist` | - | 664 | 768 | 768 |
| `coded_side_data` | - | 668 | 776 | 776 |
| `nb_coded_side_data` | - | 672 | 784 | 784 |
| `export_side_data` | - | 676 | 788 | 788 |
| `max_pixels` | - | 680 | 792 | 792 |
| `apply_cropping` | - | 688 | 800 | 800 |
| `discard_damaged_percentage` | - | 692 | 804 | 804 |
| `max_samples` | - | 696 | 808 | 808 |
| `get_encode_buffer` | - | 704 | 816 | 816 |
| `frame_num` | - | 712 | 824 | 824 |
| `side_data_prefer_packet` | - | 720 | 832 | 832 |
| `nb_side_data_prefer_packet` | - | 724 | 840 | 840 |
| `decoded_side_data` | - | 728 | 848 | 848 |
| `nb_decoded_side_data` | - | 732 | 856 | 856 |
| `alpha_mode` | - | 736 | 860 | 860 |

### `TAVIOInterruptCB` (`struct AVIOInterruptCB`, 2 fields, sizeof W32 8 / W64 16 / LP64 16)

| Field | C name | W32 | W64 | LP64 |
| --- | --- | ---: | ---: | ---: |
| `callback` | - | 0 | 0 | 0 |
| `opaque` | - | 4 | 8 | 8 |

### `TAVChapter` (`struct AVChapter`, 5 fields, sizeof W32 40 / W64 40 / LP64 40)

| Field | C name | W32 | W64 | LP64 |
| --- | --- | ---: | ---: | ---: |
| `id` | - | 0 | 0 | 0 |
| `time_base` | - | 8 | 8 | 8 |
| `start` | - | 16 | 16 | 16 |
| `end_` | `end` | 24 | 24 | 24 |
| `metadata` | - | 32 | 32 | 32 |

### `TAVStream` (`struct AVStream`, 18 fields, sizeof W32 184 / W64 216 / LP64 216)

| Field | C name | W32 | W64 | LP64 |
| --- | --- | ---: | ---: | ---: |
| `av_class` | - | 0 | 0 | 0 |
| `index` | - | 4 | 8 | 8 |
| `id` | - | 8 | 12 | 12 |
| `codecpar` | - | 12 | 16 | 16 |
| `priv_data` | - | 16 | 24 | 24 |
| `time_base` | - | 20 | 32 | 32 |
| `start_time` | - | 32 | 40 | 40 |
| `duration` | - | 40 | 48 | 48 |
| `nb_frames` | - | 48 | 56 | 56 |
| `disposition` | - | 56 | 64 | 64 |
| `discard` | - | 60 | 68 | 68 |
| `sample_aspect_ratio` | - | 64 | 72 | 72 |
| `metadata` | - | 72 | 80 | 80 |
| `avg_frame_rate` | - | 76 | 88 | 88 |
| `attached_pic` | - | 88 | 96 | 96 |
| `event_flags` | - | 168 | 200 | 200 |
| `r_frame_rate` | - | 172 | 204 | 204 |
| `pts_wrap_bits` | - | 180 | 212 | 212 |

### `TAVInputFormat` (`struct AVInputFormat`, 7 fields, sizeof W32 28 / W64 56 / LP64 56)

| Field | C name | W32 | W64 | LP64 |
| --- | --- | ---: | ---: | ---: |
| `name` | - | 0 | 0 | 0 |
| `long_name` | - | 4 | 8 | 8 |
| `flags` | - | 8 | 16 | 16 |
| `extensions` | - | 12 | 24 | 24 |
| `codec_tag` | - | 16 | 32 | 32 |
| `priv_class` | - | 20 | 40 | 40 |
| `mime_type` | - | 24 | 48 | 48 |

### `TAVOutputFormat` (`struct AVOutputFormat`, 10 fields, sizeof W32 40 / W64 64 / LP64 64)

| Field | C name | W32 | W64 | LP64 |
| --- | --- | ---: | ---: | ---: |
| `name` | - | 0 | 0 | 0 |
| `long_name` | - | 4 | 8 | 8 |
| `mime_type` | - | 8 | 16 | 16 |
| `extensions` | - | 12 | 24 | 24 |
| `audio_codec` | - | 16 | 32 | 32 |
| `video_codec` | - | 20 | 36 | 36 |
| `subtitle_codec` | - | 24 | 40 | 40 |
| `flags` | - | 28 | 44 | 44 |
| `codec_tag` | - | 32 | 48 | 48 |
| `priv_class` | - | 36 | 56 | 56 |

### `TAVFormatContext` (`struct AVFormatContext`, 75 fields, sizeof W32 368 / W64 480 / LP64 480)

| Field | C name | W32 | W64 | LP64 |
| --- | --- | ---: | ---: | ---: |
| `av_class` | - | 0 | 0 | 0 |
| `iformat` | - | 4 | 8 | 8 |
| `oformat` | - | 8 | 16 | 16 |
| `priv_data` | - | 12 | 24 | 24 |
| `pb` | - | 16 | 32 | 32 |
| `ctx_flags` | - | 20 | 40 | 40 |
| `nb_streams` | - | 24 | 44 | 44 |
| `streams` | - | 28 | 48 | 48 |
| `nb_stream_groups` | - | 32 | 56 | 56 |
| `stream_groups` | - | 36 | 64 | 64 |
| `nb_chapters` | - | 40 | 72 | 72 |
| `chapters` | - | 44 | 80 | 80 |
| `url` | - | 48 | 88 | 88 |
| `start_time` | - | 56 | 96 | 96 |
| `duration` | - | 64 | 104 | 104 |
| `bit_rate` | - | 72 | 112 | 112 |
| `packet_size` | - | 80 | 120 | 120 |
| `max_delay` | - | 84 | 124 | 124 |
| `flags` | - | 88 | 128 | 128 |
| `probesize` | - | 96 | 136 | 136 |
| `max_analyze_duration` | - | 104 | 144 | 144 |
| `key` | - | 112 | 152 | 152 |
| `keylen` | - | 116 | 160 | 160 |
| `nb_programs` | - | 120 | 164 | 164 |
| `programs` | - | 124 | 168 | 168 |
| `video_codec_id` | - | 128 | 176 | 176 |
| `audio_codec_id` | - | 132 | 180 | 180 |
| `subtitle_codec_id` | - | 136 | 184 | 184 |
| `data_codec_id` | - | 140 | 188 | 188 |
| `metadata` | - | 144 | 192 | 192 |
| `start_time_realtime` | - | 152 | 200 | 200 |
| `fps_probe_size` | - | 160 | 208 | 208 |
| `error_recognition` | - | 164 | 212 | 212 |
| `interrupt_callback` | - | 168 | 216 | 216 |
| `debug` | - | 176 | 232 | 232 |
| `max_streams` | - | 180 | 236 | 236 |
| `max_index_size` | - | 184 | 240 | 240 |
| `max_picture_buffer` | - | 188 | 244 | 244 |
| `max_interleave_delta` | - | 192 | 248 | 248 |
| `max_ts_probe` | - | 200 | 256 | 256 |
| `max_chunk_duration` | - | 204 | 260 | 260 |
| `max_chunk_size` | - | 208 | 264 | 264 |
| `max_probe_packets` | - | 212 | 268 | 268 |
| `strict_std_compliance` | - | 216 | 272 | 272 |
| `event_flags` | - | 220 | 276 | 276 |
| `avoid_negative_ts` | - | 224 | 280 | 280 |
| `audio_preload` | - | 228 | 284 | 284 |
| `use_wallclock_as_timestamps` | - | 232 | 288 | 288 |
| `skip_estimate_duration_from_pts` | - | 236 | 292 | 292 |
| `avio_flags` | - | 240 | 296 | 296 |
| `duration_estimation_method` | - | 244 | 300 | 300 |
| `skip_initial_bytes` | - | 248 | 304 | 304 |
| `correct_ts_overflow` | - | 256 | 312 | 312 |
| `seek2any` | - | 260 | 316 | 316 |
| `flush_packets` | - | 264 | 320 | 320 |
| `probe_score` | - | 268 | 324 | 324 |
| `format_probesize` | - | 272 | 328 | 328 |
| `codec_whitelist` | - | 276 | 336 | 336 |
| `format_whitelist` | - | 280 | 344 | 344 |
| `protocol_whitelist` | - | 284 | 352 | 352 |
| `protocol_blacklist` | - | 288 | 360 | 360 |
| `io_repositioned` | - | 292 | 368 | 368 |
| `video_codec` | - | 296 | 376 | 376 |
| `audio_codec` | - | 300 | 384 | 384 |
| `subtitle_codec` | - | 304 | 392 | 392 |
| `data_codec` | - | 308 | 400 | 400 |
| `metadata_header_padding` | - | 312 | 408 | 408 |
| `opaque` | - | 316 | 416 | 416 |
| `control_message_cb` | - | 320 | 424 | 424 |
| `output_ts_offset` | - | 328 | 432 | 432 |
| `dump_separator` | - | 336 | 440 | 440 |
| `io_open` | - | 340 | 448 | 448 |
| `io_close2` | - | 344 | 456 | 456 |
| `duration_probesize` | - | 352 | 464 | 464 |
| `name` | - | 360 | 472 | 472 |

### `TAVIOContext` (`struct AVIOContext`, 29 fields, sizeof W32 136 / W64 200 / LP64 208)

| Field | C name | W32 | W64 | LP64 |
| --- | --- | ---: | ---: | ---: |
| `av_class` | - | 0 | 0 | 0 |
| `buffer` | - | 4 | 8 | 8 |
| `buffer_size` | - | 8 | 16 | 16 |
| `buf_ptr` | - | 12 | 24 | 24 |
| `buf_end` | - | 16 | 32 | 32 |
| `opaque` | - | 20 | 40 | 40 |
| `read_packet` | - | 24 | 48 | 48 |
| `write_packet` | - | 28 | 56 | 56 |
| `seek` | - | 32 | 64 | 64 |
| `pos` | - | 40 | 72 | 72 |
| `eof_reached` | - | 48 | 80 | 80 |
| `error` | - | 52 | 84 | 84 |
| `write_flag` | - | 56 | 88 | 88 |
| `max_packet_size` | - | 60 | 92 | 92 |
| `min_packet_size` | - | 64 | 96 | 96 |
| `checksum` | - | 68 | 100 | 104 |
| `checksum_ptr` | - | 72 | 104 | 112 |
| `update_checksum` | - | 76 | 112 | 120 |
| `read_pause` | - | 80 | 120 | 128 |
| `read_seek` | - | 84 | 128 | 136 |
| `seekable` | - | 88 | 136 | 144 |
| `direct` | - | 92 | 140 | 148 |
| `protocol_whitelist` | - | 96 | 144 | 152 |
| `protocol_blacklist` | - | 100 | 152 | 160 |
| `write_data_type` | - | 104 | 160 | 168 |
| `ignore_boundary_point` | - | 108 | 168 | 176 |
| `buf_ptr_max` | - | 112 | 176 | 184 |
| `bytes_read` | - | 120 | 184 | 192 |
| `bytes_written` | - | 128 | 192 | 200 |

### `TAVDeviceInfo` (`struct AVDeviceInfo`, 4 fields, sizeof W32 16 / W64 32 / LP64 32)

| Field | C name | W32 | W64 | LP64 |
| --- | --- | ---: | ---: | ---: |
| `device_name` | - | 0 | 0 | 0 |
| `device_description` | - | 4 | 8 | 8 |
| `media_types` | - | 8 | 16 | 16 |
| `nb_media_types` | - | 12 | 24 | 24 |

### `TAVDeviceInfoList` (`struct AVDeviceInfoList`, 3 fields, sizeof W32 12 / W64 16 / LP64 16)

| Field | C name | W32 | W64 | LP64 |
| --- | --- | ---: | ---: | ---: |
| `devices` | - | 0 | 0 | 0 |
| `nb_devices` | - | 4 | 8 | 8 |
| `default_device` | - | 8 | 12 | 12 |

### `TAVFilterInOut` (`struct AVFilterInOut`, 4 fields, sizeof W32 16 / W64 32 / LP64 32)

| Field | C name | W32 | W64 | LP64 |
| --- | --- | ---: | ---: | ---: |
| `name` | - | 0 | 0 | 0 |
| `filter_ctx` | - | 4 | 8 | 8 |
| `pad_idx` | - | 8 | 16 | 16 |
| `next_` | `next` | 12 | 24 | 24 |

### `TAVHWDeviceContext` (`struct AVHWDeviceContext`, 5 fields, sizeof W32 20 / W64 40 / LP64 40)

| Field | C name | W32 | W64 | LP64 |
| --- | --- | ---: | ---: | ---: |
| `av_class` | - | 0 | 0 | 0 |
| `type_` | `type` | 4 | 8 | 8 |
| `hwctx` | - | 8 | 16 | 16 |
| `free` | - | 12 | 24 | 24 |
| `user_opaque` | - | 16 | 32 | 32 |

### `TAVHWFramesContext` (`struct AVHWFramesContext`, 12 fields, sizeof W32 48 / W64 80 / LP64 80)

| Field | C name | W32 | W64 | LP64 |
| --- | --- | ---: | ---: | ---: |
| `av_class` | - | 0 | 0 | 0 |
| `device_ref` | - | 4 | 8 | 8 |
| `device_ctx` | - | 8 | 16 | 16 |
| `hwctx` | - | 12 | 24 | 24 |
| `free` | - | 16 | 32 | 32 |
| `user_opaque` | - | 20 | 40 | 40 |
| `pool` | - | 24 | 48 | 48 |
| `initial_pool_size` | - | 28 | 56 | 56 |
| `format` | - | 32 | 60 | 60 |
| `sw_format` | - | 36 | 64 | 64 |
| `width` | - | 40 | 68 | 68 |
| `height` | - | 44 | 72 | 72 |

### `TAVCodecHWConfig` (`struct AVCodecHWConfig`, 3 fields, sizeof W32 12 / W64 12 / LP64 12)

| Field | C name | W32 | W64 | LP64 |
| --- | --- | ---: | ---: | ---: |
| `pix_fmt` | - | 0 | 0 | 0 |
| `methods` | - | 4 | 4 | 4 |
| `device_type` | - | 8 | 8 | 8 |

## 9. Method and limits

* C layouts were produced with `clang -Xclang -fdump-record-layouts` from
  `X:\ffmpeg\downloads\headers` (FFmpeg 9.0.2 public headers; 143 of 145 files
  byte-identical to the n9.0.2 source tree, the two generated files being
  `libavutil/avconfig.h` and `libavutil/ffversion.h`).
* Pascal layouts were produced by compiling the real binding with FPC 3.2.2 and
  Delphi 13; every field was addressed with `@V.field`.
* The temporary probe and dump files lived in `D:\Temp\alignreport` and were
  removed after the report was written, per workspace rule.
* Runtime caveat: this proves layout/symbol compatibility only. Five targets
  (`winarm64`, `linux-arm64`, `linux-loongarch64`, `macos-arm64`, `android-arm64`)
  have not been executed on real hardware or an emulator; their 228/228 exported
  symbols are covered in `kb/84`. No layout or symbol mismatch is known on any
  target.

