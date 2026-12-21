# Reader port - completion record (Z.FFMPEG.Reader.pas, FFmpeg 9.0.2)

Status: done. `reader_test` = 44 checks, `failures=0`, external decode of the
extracted stream verified with ffmpeg.exe.

## New public surface (all old names kept)
TFFMPEG_Reader: five Create overloads, OpenVideo x3, CloseVideo, ResetFit,
Reset_Fit_Second_Raster, NextFrame, ReadFrame (1 and 2 rasters), Seek, Total,
CurrentStream_Total_Frame, CurrentStream_PerSecond_Frame(Round), PSF/PSFRound/
RoundPSF/PSF_I, VideoCodec, Prefix_info, Current, Current_Frame, Width, Height,
Second_Width, Second_Height, Decoded_Memory_Size, WorkOnGPU, VideoSource.

TFFMPEG_VideoStreamReader: Create, OpenDecodec x5, OpenH264/H265/MJPEGDecodec,
CloseCodec, WriteBuffer x2, DecodedRasterNum, LockVideoPool, UnLockVideoPool x2,
ClearVideoPool, Serialized(+Tool), Auto_Write_Serialized, the three events.

Additive (new, safe for existing callers):
* `TFFMPEG_VideoStreamReader.Drain: Integer` - flushes parser + decoder at end of
  stream and returns the frames that were still inside them.
* private `FPending` - a frame produced by Seek's pre-roll, replayed on the next
  read instead of being lost.

Extraction helpers ExtractVideoAsPasH264 x2 / ExtractVideoAsH264 x2 kept,
now wrapped in try/finally (they leaked reader, writer and raster on exception;
the file-stream overload leaked the stream as well).

## Defects fixed (numbers match the header comment of the unit)
1  borrowed AVStream.codec -> own context per decoder, freed by us.
2  avpicture_get_size/fill -> av_image_alloc (+ correct linesize).
3  AVERROR_EOF inside the receive loop flushed and `continue`d -> endless loop.
4  recursive "repair" read path removed; one loop, no stack growth.
5  a rejected packet is logged and skipped instead of ending the stream.
6  unconditional `primary_output.Reset` in ReadFrame__ (crash on nil) removed.
7  second raster read the primary buffer with second dimensions -> own buffer.
8  Current came from packet pts -> frame best_effort_timestamp + time base,
   AV_NOPTS_VALUE ignored, negative times no longer forced to 0.
9  Seek did not flush the decoder -> both contexts flushed, AVSEEK_FLAG_BACKWARD,
   and frames before the target are dropped (see below).
10 nb_frames==0 -> duration * PSF fallback.
11 av_free/av_free_packet/avcodec_close -> av_frame_free/av_packet_free/
   avcodec_free_context.
12 push decoder lost the tail -> Drain().
13 ResetFit / Reset_Fit_Second_Raster left half state on allocation failure ->
   checked and reported.

## Things the tests taught us (not guessable from reading)
* **FFmpeg 9.0 changed `av_image_alloc`**: it now returns `int` (the buffer
  size) and hands the pointer back via `pointers[0]`; it no longer returns
  `uint8_t*`. Taking the return value as a pointer produced heap corruption that
  only surfaced at `av_freep`. Confirm against libavutil/imgutils.h of 9.0.2.
  The generator's original `Integer` return was right; my "fix" was wrong.
* **Seek + single-keyframe clip**: x264 default keyint makes a 2 s clip contain
  one keyframe at 0, so plain `av_seek_frame` to 1.0 s leaves the demuxer at 0
  and the next read returns frame 0. Any correct player must discard decoded
  frames until the target time; that is now done inside Seek, with the first
  frame at/after the target preserved in FPending.
* **Parser tail**: the H.264 parser keeps the last frame until it sees another
  start code. `WriteBuffer` alone yields N-1 frames for an N-frame stream;
  `Drain` must push a zero-length buffer through `av_parser_parse2` before the
  decoder flush. Test: 49 + 1 = 50.
* GPU decoders are attempted by default (same as the old unit). On a machine
  without nvcuvid the open fails and we fall back to software; the log line is
  `GPU decoder h264_cuvid unavailable, falling back to h264`. Behaviour is
  correct, but the default is noisy for tests.

## Test coverage (ffmpeg_test/reader_test)
open/geometry/duration/PSF/frame-count fallback; 50 sequential frames with
monotonic timestamps; borrow mode; second raster (own buffer/size/content);
Seek (time, new picture, ~1 s); EOF (no hang, repeat call cheap); 5 open/close
cycles; push mode (49+1 rasters, pool cleanup); ExtractVideoAsH264 (50 frames,
file decodes with ffmpeg.exe, exit 0).

## Paths
* unit: `<core-lib>\ffmpeg_new\Z.FFMPEG.Reader.pas`
* test: `<core-lib>\ffmpeg_new\ffmpeg_test\reader_test\reader_test.lpr` + `.lpi`
* log: `ffmpeg_test\reader_test\reports\reader_test.log`
* sample: `ffmpeg_test\media\sample.mp4`, `sample.h264` (34,545 B)
* extracted: `ffmpeg_test\reader_test\reports\reader_extract.h264`
