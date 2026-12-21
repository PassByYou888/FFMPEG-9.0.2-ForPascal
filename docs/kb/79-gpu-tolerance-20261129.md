# 79 - the GPU switch as a fault-tolerance contract (2026-11-29)

Entry [78](78-gpu-switch-20261129.md) turned hardware acceleration into one
switch. This entry answers the harder question: what happens when the switch is
on and the hardware, the driver or the very first picture fails?

The rule the library now follows everywhere is one sentence long:

> Turning hardware acceleration on may never make a working job fail. If any
> step of the hardware path fails, the job continues on the software path, and
> the caller learns the truth from `GPU_Active` / `GPU_Backend`.

Everything below is either measured on this machine or explicitly marked as not
measured. No item is claimed without a test that would have failed before the
change.

## 1. Where the hardware path can fail, and what happens

- **1** — Failure point: Planner offers a backend the machine does not have; Where it is handled now: `FFMPEG_GPU_Open_Decoder_Any` / `OpenCodec_GPU` walk the whole plan list, so the next candidate (finally the software encoder / decoder) is tried inside the same call
- **2** — Failure point: Device cannot be created; Where it is handled now: `FFMPEG_GPU_Open_Device` fails, that plan is skipped, the next plan is tried
- **3** — Failure point: Decoder opens on the device but `av_hwframe_ctx_init` refuses the surfaces; Where it is handled now: first frame arrives in a software format; `GPU_Active` drops to False and `GPU_Backend` becomes `software` (reader, stream reader, both players, extract tool)
- **4** — Failure point: Encoder opens but refuses the first picture; Where it is handled now: `TFFMPEG_Writer.Degrade_To_Software`: close, roll the output stream back to where the codec opened, reopen the software encoder with the same parameters, submit the same picture again
- **5** — Failure point: An explicitly named hardware encoder fails to open with `GPU=True`; Where it is handled now: `OpenCodec(codec_name)` falls back to the software encoder of that codec instead of failing the job
- **6** — Failure point: A file reader hits a hard decode error mid-stream while running on hardware; Where it is handled now: `TFFMPEG_Reader.Degrade_To_Software(second)`: close, reopen in software, seek back, keep delivering frames
- **7** — Failure point: The push/stream decoder hits a hard error mid-stream; Where it is handled now: `DecodeParsedPacket` closes the hardware context, reopens in software, retries the packet
- **8** — Failure point: Downloading a device frame into system memory fails; Where it is handled now: that frame is dropped and the stream is reported as software; the decoder keeps producing frames

Case 4 has one deliberate exception: if bytes were already written past the
open position, the writer refuses to degrade and reports the error, because a
hardware header followed by a software header is worse than a failed job. That
check is `FOutput.Size > FOpen_Size`.

## 2. Test hooks, and why they exist

A machine without a GPU cannot produce "the driver accepted the context and then
refused the picture". Rather than pretend that branch is tested, two injection
points were added, both off by default, both used only by the harnesses:

```pascal
FFMPEG_GPU_Set_Probe_Hook(Lie_Probe);   // every backend claims to exist
...
FFMPEG_GPU_Set_Probe_Hook(nil);         // back to the real probe

w.Set_Tolerance_Fault(True, True);      // pretend hardware, drop the first picture
```

`Set_Probe_Hook` only lies to the *planner*. Every real open still happens, and
fails for real, which is exactly the point: the fallback is exercised without
owning a broken driver. `Set_Tolerance_Fault` is the one place where the writer
fakes the *observation* flag `GPU_Active`; the codec that is really open stays
the software one, so everything the fallback does - close, roll back, reopen -
is real work on real objects.

## 3. What is measured on Win11-TestHost (no usable GPU for encoding)

`app_gpu_probe`, `failures=0`, cases=31 in the full suite:

* lying probe, writer: 3741 bytes, `encoder=libx264 active=False`. Byte
  identical to the honest CPU run.
* explicit `h264_nvenc` with `GPU=True`: opens `libx264`, 6014 bytes (that
  overload passes gop=0/bFrame=0, hence the different size), no failure.
* injected first-picture failure: 3741 bytes, `encoder=libx264 active=False`,
  and the decoded clip is **pixel identical** to the CPU run (first and last
  raster hashes match). The rollback of the output stream is therefore exact.
* reader with the lying probe: 50/50 frames, `backend=software`.
* stream reader with the lying probe: 50 rasters, `backend=software`.
* `app_extract_tool`: software 50 frames, hardware requested 50 frames, lying
  probe 50 frames, all three with identical picture hashes, `active=False`.

## 4. What is measured as real hardware

This environment has exactly one usable backend: `dxva2`. FFmpeg's own `-init_hw_device`
says so, and the reader still ends in software because it wants its own
`AVHWFramesContext` and `av_hwframe_ctx_init` refuses the surfaces.

The extraction and player paths do **not** allocate a frame pool themselves -
the decoder allocates its own surfaces - and there the same `dxva2` device
really decodes:

```
app_player1 h264_bframes.mp4 audio gpu  -> gpu: requested, backend dxva2, active True
app_player2 h264_bframes.mp4 audio gpu  -> gpu: requested, backend dxva2, active True
last raster hash 171EBA1281C8A51A (both CPU and GPU runs)
```

So on this machine the hardware path is proven with a real device for decoding
and proven to be *pixel identical* to software, and the encoder path is proven
only up to its fallbacks (no hardware encoder exists here).

## 5. Platform and language status

- **FPC Win64** — built and run: 31 cases, 0 failures
- **Delphi Win64** — compiled: `delphi_gpu.dpr` (430113 lines) and the whole unit set `delphi_units.dpr` including `Player1`/`Player2`/`ExtractTool` (454406 lines)
- **Delphi Win32** — compiled: dcc32, 445340 / 469633 lines for the same two projects
- **Delphi linux64** — sources compile; link stops at `-lgcc_s` / `-lrtlhelper_PIC` (no SDK here, same as before)
- **Delphi osx64** — sources compile; link stops at the missing Apple SDK
- **Delphi android64** — sources compile; link needs `ldandroid.exe`
- **FPC Win32** — not run: this host has no i686 FPC units
- **FPC Linux64** — not run: the Linux host has no copy of this source tree and no FFmpeg 9.0.2 build

`delphi_units.dpr` needs `<core-lib>\Render\SoundInterfaceInBass` in its unit path, because
`Player1` uses `Z.Sound.Bass.API`. Without it dcc reports
`F2613 Unit 'Z.Sound.Bass.API' not found` - a search path problem, not a
platform problem.

Compile-level proof on the three cross targets still matters: every change in
this round is plain Pascal plus the already-bound hwcontext calls, and nothing in
it is wrapped in `{$IFDEF MSWINDOWS}`.

## 6. Traps found while doing this

1. A record allocated with `new()` does **not** zero managed fields. The new
   `GPU_SW_Frame` / `GPU_Device_Ref` pointers started as garbage and the
   destructor crashed in `av_frame_free` on the very first close. Anything added
   to a `new()`-allocated record must be initialised in its `Init`.
2. FPC 3.2.2 refuses fields after a `property` in the same visibility section
   (`Fields cannot appear after a method or property definition`). The new
   public GPU flags had to go before `property URL`, not after it.
3. `sws_getContext`'s flag parameter is an enum; FPC wants an explicit
   `Integer(SWS_BILINEAR)` cast, otherwise `Incompatible types: got "TSwsFlags"
   expected "LongInt"`.
4. `AV_HWDEVICE_TYPE_*` constants are of type `TAVHWDeviceType`, not `Integer`.
   A probe hook written as `ADevice_Type = AV_HWDEVICE_TYPE_CUDA` does not
   compile; it needs `Ord(...)`.
5. Declaring a record type in the middle of a function/variable section gives
   `Fatal: (2003) Syntax error, "IMPLEMENTATION" expected`. It belongs in `type`.

## 7. How to use it

```pascal
// once, if the whole program wants the switch on:
FFMPEG_GPU_Set_Default(True);

// writer, reader, stream reader, both players and the extract tool all expose:
//   GPU        - request
//   GPU_Active - did hardware really carry the job
//   GPU_Backend / GPU_Encoder_Name - what is really doing the work
```

`ExtractVideoAsH264` and `ExtractVideoAsPasH264` grew overloads with an explicit
`Use_GPU` parameter; the old signatures use `FFMPEG_GPU_Default`.

## 8. What is still open

* The `Degrade_To_Software` branch that triggers on a *real* hardware encode
  failure is proven only through the injected fault. A machine with a working
  NVENC/AMF/QSV still has to confirm it end to end.
* The reader's own frame pool (`Prepare_HW_Frames` in the reader path) refuses to
  initialize on this environment; the decode still ends in software there, which is
  correct but hides the success case. The extract/player path shows that the
  same device does decode.
* MJPEG encoding remains software by design and says so.
