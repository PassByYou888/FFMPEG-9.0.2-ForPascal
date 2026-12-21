# 82 - Live pull presentation: the window, not the decoder, was the 15 fps ceiling

Date: 2026-12-15
Scope: `<demos>\FFMPEG_Demo\_906_LivePullLab` (Lazarus / FPC, Win64)
Question answered: "is the pull demo playing through OpenGL, and if so why is it
so choppy when a GPU blit should be free?"

## The premise was wrong, so the answer starts there

`_906` does not use OpenGL. The first line of every run says it:

    start pull: rtsp://127.0.0.1:8554/live/stream1 (tcp, gpu False, reconnect True)

`gpu False` means: libavcodec software decode, `swscale` / Z raster copy into a
`TZBitmap`, then a Win32 GDI `StretchBlt` into a `TPaintBox`. `TPaintBox` is an
LCL `TGraphicControl`: it owns no window handle and there is no GL context
anywhere in the process. So "OpenGL should be fast" cannot explain anything
here - and the measurment below shows nothing in the decode path was slow
either.

## Three real ceilings, found in this order

Every number below comes from the demo's own `present:` line, logged once a
second:

    present: decoded 25.0 fps, shown 25.6 fps, copy 0.6 ms, blit 1.1 ms, timer 10/s 0.0 ms

### 1. The demo throttled itself to 15 fps (defect in the demo)

`tmrUiTimer` gated repaints on a clock: `GetTimeTick - FLast_Paint >= 66`, i.e.
at most 15 pictures per second, while the stream runs at 25. A timer-driven
preview can only ever be as fast as its period, and 66 ms is 15 fps.

Fix: gate on the frame sequence instead of the clock. The worker bumps
`FFrame_Seq` (Int64) inside the raster lock after `FRaster.Assign`; the GUI
compares it with `FShown_Seq`. New picture -> paint, same picture -> nothing to
do. No timer period is involved at all.

### 2. `HALFTONE` stretching cost 10.7 ms per frame (defect in the demo)

`SetStretchBltMode(..., HALFTONE)` on a 1280x720 source measured **10.7 ms
average, 4.6-14.7 ms spread** - by itself a 16 fps ceiling, and the reason the
window felt jerky rather than slow: the cost varies per frame.

Fix: choose the mode from the actual scale factor.

* destination width >= 7/8 of the source width: keep `HALFTONE` (there is
  almost nothing to resample, and the dithering is worth it).
* otherwise: `COLORONCOLOR`, which is a straight decimation and cannot dither.

Result: blit fell to **0.9-2.4 ms**, and later to 0.6-3.9 ms at the larger
window sizes used in the final run.

### 3. `TTimer` cannot drive 25 fps here, and `OnIdle` is not a substitute

After the blit got cheap, `shown` still sat at 18-19 fps. A counter added to the
timer handler showed a `TTimer` set to 40 ms (then 25 ms) actually firing
**32 times per second**, and `shown` tracked that number exactly.

Two dead ends, both measured and both removed from the code:

* `Application.OnIdle` with `Done := True`: setting the UI timer to 100 ms made
  `shown` drop to **9-10 fps**, which proves `OnIdle` on this widgetset only
  runs when a message happens to arrive. It cannot pace a preview.
* `InvalidateRect(pbView.Handle, ...)`: `TPaintBox` has no `Handle` and no
  `HandleAllocated` - FPC rejects it with 5038.

What works: the worker asks for a repaint as soon as it has decoded a picture,
through LCL's own thread-safe entry point

    if InterlockedExchange(FRepaint_Pending, 1) = 0 then
        Application.QueueAsyncCall(Request_Paint, 0);

and `Request_Paint` (GUI thread) calls `pbView.Invalidate`. The
`InterlockedExchange` coalesces requests, and because Windows merges `WM_PAINT`,
a slow moment **drops** pictures instead of queueing them - a live preview must
show the newest frame, never a backlog. `FClosing` is set in `FormClose` and
`FormDestroy` so a late worker never queues into a dead form.

FPC note: the method is passed **without** `@`. With `@` FPC 3.2.2 answers
`Error: (4004) Variable identifier expected` at that argument.

The UI timer was then reduced to 100 ms (10 Hz) and does only text: status pump,
log flush, label refresh, the once-a-second `present:` line, and auto-stop. A
100 ms timer no longer influences the picture rate at all, which is the point.

## A self-inflicted black screen worth remembering

Moving the copy into the paint handler left an `if FCapBits = nil then exit;`
guard at its top. `FCapBits` is the DIB section that `Render_Preview` creates -
so the first paint exited before the surface existed, forever: no `present:`
line appeared and the preview stayed black. Lesson: **never guard on the output
of the call you are about to make.** The guard now sits after `Render_Preview`.

## Measured result

30 s run, `_905` pushing `-auto:30`, `_906` pulling `-auto:30`, mediamtx on the
same box, software decode, no GPU path:

- **decoded** — before: 25.0 fps; after: 24.8-25.6 fps
- **shown (window)** — before: 16.5 fps (and 18-19 after only the blit fix); after: **23.8-25.6 fps**
- **copy (DIB)** — before: -; after: 0.0-2.2 ms
- **blit (StretchBlt)** — before: 4.6-14.7 ms; after: 0.6-3.9 ms
- **total paint** — before: ~11 ms avg; after: 1.1-5 ms
- **reconnects** — before: 0; after: 0 (727 frames, average 24.2 fps)

So the window now tracks the source at 25 fps with roughly 10 % of one core for
the whole decode + present path. No GPU path is needed to reach the source frame
rate at 720p; a hardware decode / zero-copy path would only matter for 1080p50+
or for several streams at once.

## What is *not* verified, on purpose

A GDI screenshot of an LCL form taken during an unattended run comes back black
(twice over: `BitBlt` from the desktop DC of a non-foreground window, and
`PrintWindow` on this widgetset returns an empty surface). The code documents
this where `Save_Frame` lives. Presentation is therefore proven by the counters
(`shown`, `copy`, `blit`, all inside `pbViewPaint`) plus the saved
`_frame.png`, not by a picture of the window. Do not claim otherwise.