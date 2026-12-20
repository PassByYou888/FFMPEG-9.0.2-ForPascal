# Z.FFMPEG.Reader.pas - analysis and port plan

Source read in full: `X:\ffmpeg\Z.FFMPEG.Reader.pas`, 1,423 lines.

## What the unit does

Two independent classes plus four convenience functions.

### TFFMPEG_Reader (demux + decode from a container/URL)

* Owns `AVFormatContext`, a video `AVCodecContext`, an audio `AVCodecContext`,
  one packet, one decoded frame, one BGRA frame + its buffer + an `SwsContext`,
  and optionally a second BGRA frame + `SwsContext` (thumbnail/preview path).
* `OpenVideo` builds an option dictionary (buffer_size, timeouts, rtsp
  transport selection), opens the source, scans streams, optionally tries a
  GPU decoder (`h264_cuvid` / `hevc_cuvid`) with a CPU fallback, allocates the
  frames and the sws context.
* `NextFrame` / `ReadFrame` demux one video packet, send it to the decoder and
  receive one frame; `ReadFrame` additionally converts to BGRA and hands the
  pixels to a `TMRaster` either as a copy or as a borrowed work memory.
* `Seek`, `Total`, `CurrentStream_Total_Frame`, `CurrentStream_PerSecond_Frame`
  expose timing information.
* Every public entry point wraps the internal routine in `try ... except` and
  returns False, i.e. errors are swallowed (`DoStatus` only).

### TFFMPEG_VideoStreamReader (push mode, no container)

* Feed arbitrary bytes (`WriteBuffer`) of an elementary stream; a
  `AVCodecParserContext` splits them into packets, each packet is decoded, each
  decoded frame is converted to BGRA and turned into a `TMRaster` pushed into
  `FVideoRasterPool` under a `TCritical`.
* Hooks: `OnWrite_Buffer_Before`, `OnWrite_Buffer_After`,
  `OnVideo_Build_New_Raster`; optional `TRasterSerialized` auto-serialisation.

### Free functions

`ExtractVideoAsH264` (through TFFMPEG_Writer and libx264) and
`ExtractVideoAsPasH264` (through `Z.h264.TH264Writer`, pure Pascal encoder).
Both read the source through `TFFMPEG_Reader`, so Reader is required by
Writer-tests as well.

## Dependencies

`Z.Core`, `Z.PascalStrings`, `Z.UPascalStrings`, `Z.UnicodeMixedLib`,
`Z.MemoryStream` (TMS64), `Z.ListEngine` (TMR_List), `Z.Status` (DoStatus,
RaiseInfo), `Z.MemoryRaster` (TMRaster, TRasterSerialized, NewRaster,
CopyRColor), `Z.Geometry2D` (FitRect/RectV2/RoundWidth), `Z.h264` (pas encoder),
and `Z.FFMPEG.Writer` in the implementation section.

## API surface that must be preserved

`TFFMPEG_Reader`: Create overloads (5), Destroy, PrintDecodec,
OpenVideo (3 overloads), CloseVideo, ResetFit, Reset_Fit_Second_Raster,
NextFrame, ReadFrame (2), Seek, Total, CurrentStream_Total_Frame,
CurrentStream_PerSecond_Frame(Round), PSF/PSFRound/RoundPSF/PSF_I properties,
VideoCodec property, public fields Prefix_info, Current, Current_Frame,
Width, Height, Second_Width, Second_Height, Decoded_Memory_Size.

`TFFMPEG_VideoStreamReader`: Critical, Decoded_Memory_Size, Last_Codec_Param,
three events, Serialized/Serialized_Tool/Auto_Write_Serialized, Create,
Destroy, PrintDecodec, OpenDecodec (5 overloads), OpenH265/H264/MJPEGDecodec,
CloseCodec, WriteBuffer (2), DecodedRasterNum, LockVideoPool,
UnLockVideoPool (2), ClearVideoPool.

Global: `FFMPEG_Reader_BufferSize` (8 MB on 64 bit), `h264_gpu_decoder`,
`h265_gpu_decoder`.

`zAI` calls: `TFFMPEG_Reader.Create(source)`, `.ReadFrame(raster, bool)`,
`.Width/.Height`, `.Seek`, `.Total`, `.Current`, `.CurrentStream_*Frame`,
`.CloseVideo`; `TFFMPEG_VideoStreamReader.OpenDecodec/WriteBuffer/
LockVideoPool/UnLockVideoPool/DecodedRasterNum`. Nothing touches C structures.

## Deprecated 4.0 API used here and its 9.0 replacement

| old | 9.0 |
| --- | --- |
| `av_codec_next` | `av_codec_iterate` (opaque iterator, 3.0+) |
| `AVStream.codec` | `AVStream.codecpar` + `avcodec_alloc_context3` + `avcodec_parameters_to_context` |
| `avcodec_close` | `avcodec_free_context` |
| `av_free_packet` | `av_packet_unref` + `av_packet_free` |
| `avpicture_get_size/fill` | `av_image_get_buffer_size` / `av_image_alloc` (or `av_image_fill_arrays`) |
| `av_get_default_channel_layout` | `av_channel_layout_default` |
| `swr_alloc_set_opts` | `swr_alloc_set_opts2` |
| `AVCodecContext.channels/channel_layout` | `ch_layout` (embedded `AVChannelLayout`) |

## Defects found while reading (must be fixed, not carried over)

1. `NextFrame__`: in the `AVERROR_EOF` branch it calls `avcodec_flush_buffers`
   and then `continue`, inside the `while True` receive loop. `avcodec_receive_frame`
   keeps returning EOF, so a decoder that reached EOF spins forever.
2. `ReadFrame__` ends with `primary_output.Reset;` outside any nil check; the
   next-frame variant and callers that pass `nil` would fault.
3. `ReadFrame__`, second-raster branch without copy:
   `second_output.SetWorkMemory(FFrameRGB^.data[0], Second_Width, Second_Height)`
   uses the *primary* buffer with the *second* dimensions. Wrong pixels and a
   source rectangle bigger than the buffer -> out-of-bounds reads.
4. `Seek` never flushes the decoder after `av_seek_frame`, so the next frames
   delivered can belong to the pre-seek position (decoder still holds reference
   frames). `Seek(0)` hides this by closing and reopening the file.
5. `Current` is derived from `AVPacket_ptr^.pts`. For B-frame streams the
   packet pts of the packet that produced the frame is not the frame's
   presentation time; `av_q2d(time_base) > 0` guard also silently drops valid
   negative timestamps.
6. `av_free(FFrame)` and `av_free(FFrameRGB)` instead of `av_frame_free`:
   the frame's `AVBufferRef`s are never unreferenced -> leak per open/close.
7. Option dictionaries (`AV_Options` in `OpenVideo`, `AV_Options` in
   `InternalOpenDecodec`) are never freed with `av_dict_free`.
8. `avpicture_get_size(...)` result is multiplied by 4 before `av_malloc`,
   because the buffer is allocated for BGRA twice. Wasteful, hides size errors.
9. GPU decoder attempt calls `avcodec_open2` twice on the same context
   (first with the GPU codec, then with the CPU codec). After a failed open the
   context is not in a defined state; a fresh context is required for the
   fallback.
10. Audio `AVCodecContext` is the stream-owned one in 4.0; in 9.0 there is no
    stream-owned context at all, so it must be allocated from `codecpar` and
    freed explicitly.
11. `WriteBuffer` never drains the decoder (no `avcodec_send_packet(nil)` +
    receive loop), so the last frames of an elementary stream are lost.
12. `Width`/`Height` are read from the codec context at open time; frames that
    change size (adaptive streams) are not handled, `ResetFit` uses the stale
    values.

## Port decisions

* Keep every public name and signature; `zAI` must build unchanged.
* Own both codec contexts: `avcodec_alloc_context3` + `parameters_to_context`
  for video and audio, freed in `CloseVideo`.
* Use `av_frame_alloc` + `av_image_alloc` for the BGRA frames; free with
  `av_frame_free` (which also frees the buffer when `buf[0]` is set).
* Timing from `frame^.best_effort_timestamp` when available, falling back to
  `frame^.pts`, converted with the stream time base; negative timestamps kept.
* `Seek`: `av_seek_frame` + `avcodec_flush_buffers` on both contexts, plus
  packet unref.
* `av_codec_iterate` loop for `PrintDecodec` (both classes).
* `ExtractVideoAsH264` / `ExtractVideoAsPasH264` keep their behaviour; they
  depend on the ported Writer and on `Z.h264`.
* Behaviour that is deliberately unchanged: exceptions are still swallowed by
  the public entry points (that is what callers rely on), but the internal
  routines now log through `DoStatus` with the source prefix, and every failure
  path leaves a consistent state.

## Test plan for the port

`ffmpeg_test/reader_test` (lazbuild, relative paths):

1. open `sample.mp4` (h264 320x240 25 fps + aac stereo, created by ffmpeg.exe);
2. verify Width/Height, Total, PSF, Total_Frame fallback;
3. decode N frames with copy mode and with borrow mode, checksum the pixels
   (must differ between frames of `testsrc`);
4. second raster: `Reset_Fit_Second_Raster` then `ReadFrame(primary, second,
   True)` and verify the second raster has the requested size and non-zero
   pixels - this is the branch with defect 3;
5. `Seek(1.0)` and verify `Current` jumps to ~1 s and pixels change;
6. close, reopen, repeat once to catch leaks via `Decoded_Memory_Size`
   consistency (a leak test with a hard counter needs a debug allocator; the
   real leak check is done by eye on the free path plus a repeated open/close
   loop watching process memory);
7. push mode: feed the raw h264 elementary stream (extracted with ffmpeg.exe
   `-f h264`) into `TFFMPEG_VideoStreamReader.WriteBuffer`, expect decoded
   rasters and the pool API to work, including `UnLockVideoPool(True)`;
8. `PrintDecodec` must list decoders without crashing.

## Pixel layout of TMRaster (verified empirically, not from comments)

`ffmpeg_test\scratch\pixprobe` prints the raw bytes that `RColor()` produces:

```
RED    TRColor=$FFFF0000  bytes[0..3]= 00 00 FF FF
BLUE   TRColor=$FF0000FF  bytes[0..3]= FF 00 00 FF
GREEN  TRColor=$FF00FF00  bytes[0..3]= 00 FF 00 FF
A255   TRColor=$FF010203  bytes[0..3]= 03 02 01 FF
```

So a `TMRaster` pixel is stored as B,G,R,A in memory and the 32 bit value is
`$AARRGGBB` (Windows TRGB32 order). The correct AVPixelFormat for a direct
`raster.Bits` hand-off is therefore **AV_PIX_FMT_BGRA**, which is what the old
code already used. Do not "fix" this to RGBA: `Z.Agg.Color32` defines several
orderings and only the measurement above is authoritative.
