# Z.FFMPEG.ExtractTool.pas - analysis and port plan (old unit 681 lines)

## What it does
Pull-based decoder for *all* streams of a file/URL at once. One packet per
iteration, each audio/video stream keeps its own decoder, and the caller
receives a frame through `OnVideo` / `OnAudio` (the decoded `AVFrame` stays
owned by the unit). Used where a player needs separate video and audio
pipelines without the pooling of the Reader.

## Public surface that must survive
`TFFMPEG_Extract_Tool_Codec_Stream_` (CodecContext, Codec, StreamIndex, Stream,
SWS_CTX, FrameRGB, FrameRGB_buffer, SWR_CTX, Frame, TB, Init, Free, IsVideo,
IsAudio), the pool type, `TFFMPEG_Extract_Tool_Video_Transform`
(Trigger, Width, Height, Ready, Create(.., TGeoFloat, TGeoFloat), Transform),
`TDecode_State`, `TOn_Frame`, `TVideoStream_Size_Pool` (TBigList<TRectV2>), and
`TFFMPEG_Extract_Tool` itself with every field and method:
URL, Current_Video, Current_Audio, Current_*_Time/Frame/Packet_Num, Width,
Height, Ready, Enabled_Video, Enabled_Audio, OnVideo, OnAudio, Create, Destroy,
OpenURL, ReadAndDecodeFrame, Close, Seek, Get_VideoStream_Fit, VideoTotal,
CurrentVideoStream_Total_Frame, CurrentVideoStream_PerSecond_Frame(Round),
VideoPSF, and the four Audio* equivalents.

## Defects found in the old unit
1  `BuildCodec` walks `FFormatCtx^.streams` and uses `av_st^^.Codec` - neither
   the pointer array nor the field exists in 9.0.
2  The decoder context is the stream's own; opening it mutates the demuxer
   state and `avcodec_close` leaves it unusable. Must own one context per
   stream (alloc + parameters_to_context + free).
3  `FrameRGB_buffer := av_malloc(avpicture_get_size(...) * sizeof(Cardinal))`
   allocates four times the needed size and never uses linesize - the buffer is
   over-allocated *and* the frame is filled with avpicture_fill, both gone.
4  `Transform` reads `Input^.CodecContext^.Height` but scales into
   `FrameRGB` sized by Width/Height computed from the *class* fields: with more
   than one video stream the last one wins and the other reads out of range.
5  `Free` calls `avcodec_close` instead of freeing the context, `av_free` on an
   `AVFrame` (leaks its buffers) and never frees the codec context at all.
6  `ReadAndDecodeFrame` recurses on AVERROR_EAGAIN (`Result :=
   ReadAndDecodeFrame()`), i.e. once per packet: stack depth grows with stream
   length and the recursion result is the only frame the caller sees - all
   other frames produced by the same packet are dropped.
7  On AVERROR_EOF it calls `avcodec_flush_buffers` and `continue`s; the next
   receive returns EAGAIN and recurses again. No stream can end cleanly.
8  `Current_*_Stream_Time` comes from `FPacket^.PTS` (packet, not frame; wrong
   with B-frames, identical for every frame of one audio packet) and is only
   assigned when `PTS > 0`, so a negative start offset is silently dropped.
9  `Close` calls `av_free_packet` (removed) on a packet from `av_packet_alloc`
   and does not reset `Ready`, `Enabled_*` or `OnVideo/OnAudio`.
10 `OpenURL` never closes the previous file (it only cleans the stream pool),
    and never frees the option dictionary.
11 `Seek` uses `second = 0` (exact float compare), `av_seek_frame(..., -1,
    second*AV_TIME_BASE, AVSEEK_FLAG_ANY)` (ANY may land on a non-keyframe) and
    flushes nothing: after a seek the decoder can emit pictures from the old
    position, and frames before the target are delivered as if they were at it.
12 `VideoTotal/AudioTotal` dereference `FFormatCtx` without a nil check.
13 `CurrentVideoStream_Total_Frame` trusts `nb_frames` (usually 0).
14 Unused `gpu_decodec` variable and `TB` (Num/den with no den==0 guard).

## Design of the new unit
* One `AVCodecContext` per stream, owned by the codec-stream record; `Stream`
  is kept for time base and info only.
* Video output frames: `av_frame_alloc` + `av_image_alloc` sized by the
  *per-stream* target rectangle. Additive fields `Out_Width`, `Out_Height`
  store it; the class `Width/Height` mirror the current video stream.
* `ReadAndDecodeFrame` becomes a loop with a receive-first policy: every call
  first polls each enabled stream for output, then reads one packet. This is
  what makes multi-frame packets (audio) correct - nothing is skipped.
* End of stream is a state, not an exception: when `av_read_frame` reports
  EOF the unit sends a nil packet to every enabled decoder, keeps draining, and
  reports `dsError` only after all of them are done.
* Frame timestamps come from `best_effort_timestamp` (fallback `pts`), scaled
  with the stream time base; `AV_NOPTS_VALUE` leaves the time untouched.
* `Seek` seeks to the video stream time base with `AVSEEK_FLAG_BACKWARD`,
  flushes every decoder, resets the counters and silently discards the frames
  before the target (a private `ReadFrameInternal(FireEvents=False)` path), so
  the first frame the caller sees is the one at/after the requested time.
* `Close` resets `Ready`, the counters and the event handlers; `OpenURL`
  starts with `Close` and frees the option dictionary.

## Test plan (ffmpeg_test/extract_test)
1 open sample.mp4: Ready, Width/Height 320x240, two streams, video enabled /
  audio disabled by default
2 read 50 video frames: dsVideo each, OnVideo fired 50 times, frame size,
   timestamps 0...1.96, packet count == frame count
3 enable audio: dsAudio frames arrive, OnAudio count > 0, audio time advances
4 frame timestamps: no negative, no backwards jumps on video
5 transform: 160x120 output, own buffer, pixels non-zero, copy and borrow
6 Seek(1.0): next video frame time ~1.0, not 0.0; picture differs from frame 0
7 after reading to the end: dsError, repeated calls stay dsError, no hang
8 Close then VideoTotal/PSF: no crash, zeros
9 Get_VideoStream_Fit returns a rect matching the requested box
## Result (test passed)
`extract_test`: 44 checks, `failures=0`, exit 0. Log:
`ffmpeg_test/extract_test/reports/extract_test.log`.

Measured on `media/sample.mp4` (320x240 h264 25 fps + aac 44100 stereo):
* video: 50 frames, first at 0.000 s, last at 1.960 s, timestamps monotonic,
  OnVideo fired exactly 50 times, packet counter >= frames.
* audio (Enabled_Audio := True): delivered while interleaved with video -
  301 calls produced 87 audio frames, time up to 1.997 s; AudioPSF reports the
  sample rate 44100 (old code read r_frame_rate, same value here by luck).
* transform 160x120: copy and borrow give identical fingerprints; per-stream
  Out_Width/Out_Height stay 160x120.
* Seek(1.0): next frame at 1.000 s (old behaviour would have been 0.0 with a
  single-keyframe clip), picture differs from frame 0.
* end of stream: dsError after 50 video frames, repeated calls immediate.
* Close: Ready false, geometry 0, all counters 0, info functions 0, reads
  dsError. Four OpenURL cycles each delivered a frame and restarted counters.

Notes for callers:
* `ReadAndDecodeFrame` returns one frame per call; when both streams are
  enabled the two frame types interleave, so a caller that wants a video frame
  must loop until `dsVideo` (unchanged from the old contract).
* The decoded `AVFrame` belongs to the unit and is reused: copy it inside the
  event handler or immediately after the call.
