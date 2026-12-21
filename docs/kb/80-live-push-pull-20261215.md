# Live push / pull: publisher, receiver, and the two demos (2026-12-15)

Working note for the publishing side of the port. Everything below was verified
by a build or a run on this machine (Win64, FFmpeg 9.0.2 shared,
`<core-lib>\zAI\Binary`), not by reading the intent of the code.

Units covered:

- **`<core-lib>\ffmpeg\Z.FFMPEG.Pusher.pas`** — RTMP / RTSP / file publisher. Generates no pixels of its own: it takes a `TMRaster` plus optional PCM and muxes them.
- **`<core-lib>\ffmpeg\Z.FFMPEG.Reader.pas`** — Receiver / decoder, unchanged in shape but two behaviour fixes below.

Demos:

- **`_179_ffmpeg_pusher_LivePush`** — Where: `<demos>\ZAI_Demo\_179_...` (FMX, Delphi 13); Build: `dcc64`, target `..\Binary`
- **`_905_LivePushLab`** — Where: `<demos>\FFMPEG_Demo\_905_...` (LCL, FPC); Build: `lazbuild`, target `..\Binary`
- **`_906_LivePullLab`** — Where: `<demos>\FFMPEG_Demo\_906_...` (LCL, FPC); Build: `lazbuild`, target `..\Binary`

Both compilers build the publisher: `_179` links `dcc64` in 13.4 s
(445 283 lines); `_905` links `lazbuild` for x86_64-win64. That is the
"one library, two compilers" requirement, and it is the only reason the two
push demos exist side by side.

---

## 1. Pixel order of a `TMRaster` (settled, do not re-litigate)

`<core-lib>\Render\Z.MemoryRaster.pas:54`

```pascal
TBGRAColorEntry = packed record case Byte of
  0: (B, G, R, A: Byte);
```

and `TRColorEntry = TBGRAColorEntry`. **Byte 0 is blue.** So a raster holds
BGRA, and `Z.FFMPEG.Pusher.pas` is right to hand `AV_PIX_FMT_BGRA` to `sws`.

Why this needed writing down: a previously "fixed" bug had switched the pusher
to `AV_PIX_FMT_RGBA` after looking at a saved PNG. That reasoning is invalid.
Z's `RColor()` and Z's PNG encoder both go through `TRColorEntry`, so they agree
with each other no matter which order the bytes are in — a correct looking PNG
proves nothing about memory layout. The only valid evidence is the field order
above, confirmed by decoding the published stream with `ffmpeg`:

* default (`Input_Format_RGBA = False`): `left=253,0,0  right=0,0,254` — red on
  the left, blue on the right, i.e. correct;
* with `-rgba`: left and right swap, which is what the switch is for.

Consequence for callers: build colours through `RColor()` or by assigning the
`B, G, R, A` fields. `r or (g shl 8) or (b shl 16)` produces RGBA and swaps red
with blue on the wire. `Z.FFMPEG.Pusher` exposes `Input_Format_RGBA` for callers
that really do hold RGBA (some camera SDKs do), and logs which format the scaler
was built for.

## 2. Publisher: three defects found by running it, not by reading it

**a) `IfThen` evaluated both branches.** `Open_Container` ended with

```pascal
DoStatus(..., IfThen(FAudio_Stream <> nil, FAudio_Stream^.index, -1));
```

`IfThen` is an ordinary function, so `FAudio_Stream^.index` is evaluated even
when the test is false. With audio disabled the pointer is nil and the very
first successful connect crashed the process. Every demo so far had audio on, so
it was never seen. Replaced with an explicit `if ... then ... else ...`.

**b) The pacing dropped frames it did not have to.** The pusher took the
nearest slot (`expected := ((now - start) * fps + 500000) div 1000000`) and
dropped whenever `expected < FNext_Video_PTS`. A producer whose frame lands in
the second half of its own slot is rounded *up* into the next slot, which then
looks like a duplicate and the following frame is dropped for it. Measured on
`_179`: 5–8 % drops with a 25 fps producer on an idle machine. The rule is now
"a frame may fill the next slot as long as the PTS still increases", i.e.

```pascal
if (FNext_Video_PTS - expected) > 1 then drop else expected := FNext_Video_PTS;
```

After the change: `_179` 257/257, 256/256, 250/250 — **drop 0**, 25.5 fps,
0 write errors, three consecutive runs.

**c) `Close` destroyed the session duration.** `Close` cleared `FStart_US`
before the status line was composed, and the `Stats` getter derives
`Live_Seconds` from `FStart_US` and overwrote the field with `0` when it was
zero. So after `Close`, `Stats.Live_Seconds` was always `0.0` and the closing
status line said `0.0 s`. Fixed: `Close` freezes the duration into
`FStats.Live_Seconds` before resetting the clock, and the getter no longer
overwrites a frozen value. Verified: `_905` `-auto:12` now logs `12.0 s`,
`_179` logs `10.2 s`.

## 3. Receiver: the read had no working timeout

`OpenVideo` passed `stimeout` to `avformat_open_input`. That option was renamed
in FFmpeg 6/7 and removed later, and **an unknown option is silently ignored** —
the worst possible failure for a live link: a dead camera leaves `ReadFrame`
blocked in the demuxer for ever, so the caller cannot tell "no picture yet" from
"the link is gone", and a reconnect loop never gets control back.

Measured: `_906` pulling a live RTSP stream, server killed, the app never
returned and had to be killed by hand (3.5 s of CPU over 10 min of wall time —
parked in a read).

Fixed by passing all three names with the same value, because each one covers a
different protocol path:

```pascal
av_dict_set(@AV_Options, 'stimeout',   v, 0);   // pre-6.0 RTSP name
av_dict_set(@AV_Options, 'timeout',    v, 0);   // current RTSP name
av_dict_set(@AV_Options, 'rw_timeout', v, 0);   // generic AVIO: rtmp, udp, tcp
```

and by exposing it: `TFFMPEG_Reader.IO_Timeout_MS` (default 6 000 ms, `0`
restores the old wait-for-ever behaviour, applied at the next open). Verified
end to end with `_906`: kill the server mid-stream →

```
05:09:36.412  playing: h264 1280x720 25 fps (software)
... server killed ...
             read ended: link lost or end of file
             reconnect 1 in 500 ms
             open failed, will retry        (x2, ~6.5 s per attempt)
04:58:33.761  playing: h264 1280x720 25 fps (software)
04:58:56.201  worker finished: 771 frames, 3 reconnects, average 25.0 fps
```

i.e. the receiver notices, keeps trying with a 0.5 → 2 s backoff, and comes back
on its own when the server does. Local file playback is unaffected by the new
options: `_906 -url:test.mp4` decoded 750 frames of a 2 s file (15 opens, each
50 frames) with no errors.

## 4. What the demos show and where the numbers come from

`_905` (push) and `_906` (pull) are deliberately a pair: 905 publishes a test
pattern, 906 receives it, and each window reports only what that side measured.

* Preview is a **top-down 32 bit DIB section** blitted with `StretchBlt`, not
  `TBitmap` and not the Z draw engine. Two dead ends are recorded here so they
  are not tried again: `TBitmap.RawImage` is not backed by memory until the
  bitmap has been through the canvas (writing into it produced a black preview
  while `<exe>_frame.png` was correct), and `TDrawEngineLCLControl` crashed with
  an access violation inside its own `Engine` paint path.
* Unattended evidence is `<exe>_frame.png` (the frame that was on the wire /
  the frame that was decoded) plus `<exe>_run.log`. A GDI capture of an LCL form
  from inside the process comes back black twice over: `BitBlt` from the form's
  own DC only sees the form background because every child control paints into
  its own DC, and `PrintWindow` returns a blank surface. The window itself is
  checked by hand from outside.
* Only the GUI thread touches a `TMemo`; the worker logs into a locked
  `TStringList` and a 40 ms timer drains it. Writing to the memo from the worker
  crashed the demo on its first run.
* `Close` does not end an LCL application (`Application.Terminate` does), and an
  unattended run waits for a worker that is parked in a socket read only until a
  deadline (`C_Worker_Grace_MS = 10 000`), then exits with code 4 instead of
  hanging for ever.
* `_906` reports *worst gap* between delivered frames, not "decode time".
  `ReadFrame` parks inside the demuxer until the next picture, so its duration is
  the frame interval plus the decode — calling that decode time would be a
  number that looks like a measurement and is not one.

Measured numbers with mediamtx (`<core-lib>\zAI\Binary\mediamtx.exe`, config declaring
`live/stream1`, RTSP 8554 / RTMP 1935):

- **`_905 -auto:16` RTMP** — 390/399 frames, drop 9, audio 688, key 8, 266 kB/s, connect 1, write err 0, `12.0 s`-class duration fixed
- **`_905` `_179` at 25 fps** — drop 0 over 250–257 frame runs
- **`_906 -auto:14` RTSP** — 317 frames, 0 reconnects, average 22.5 fps (includes the 2.5 s probe)
- **`_906` link cut** — 3 reconnects, recovery, 771 frames, 25.0 fps
- **`_906` dead port** — `open failed, will retry`, exit 0 after the auto window

`_905` still drops ~2 % because its pacing uses `TCompute.Sleep(1)` as a coarse
tick; `_179` uses a QPC deadline plus a waitable timer and reaches 0. That is a
demo-side limit, not a library one, and is left visible rather than hidden.

## 5. LCL / FPC facts that cost time

* `TMRaster.SaveToFile` is a **procedure** in FPC and a function in Delphi —
  check `FileExists` instead of a return value.
* `Copy(TStrings, index, count)` does not exist; copy element by element.
* `TDrawEngineInterface` has `FillBox(rect, color)`; `TDrawEngine` has no
  `FillRect`.
* `TDrawEngineLCLControl` does not publish `TabOrder`, so a `.lfm` that sets it
  fails to stream ("Unknown property 'TabOrder'").
* `SystemString`, `TPascalString` and friends live in `Z.PascalStrings`; a unit
  that only uses `Z.Core` does not see them. Same for the status hook types in
  `Z.Status`.
* `AddDoStatusHookM(nil, Method)` works: the token is only a key, and `nil` is
  the right token from a `TForm`, which is not a `TCore_Object`.
* FPC cannot use a network path (`\\fileserver\...`) for unit search; the local
  `<zlib>\root` junction plus a `-Fu` block in `fpc.cfg` is what makes the
  shared library usable from Lazarus.
* `-O2` on a bare `fpc.exe` command line hits internal error 200510011 in
  `Z.Core.BigList.inc`; the same code builds at `-O2` through `lazbuild`. Build
  the demos with `lazbuild`, not with a hand written `fpc` line.

## 6. Open questions

* `_905` drop rate (2 %) — closing it means porting the `_179` timer scheme.
* Audio on the receiving side: `_906` is video only. The reader decodes audio,
  but nothing in this demo set plays it, so A/V sync on the pull path is
  unverified.
* SRT is accepted by the publisher (libavformat handles the URL) but has not been
  exercised here.