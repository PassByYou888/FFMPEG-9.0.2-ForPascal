# 83 - RTSP pull with a ZEngine OpenGL presenter (Lazarus / FPC)

Demo: `<demos>\FFMPEG_Demo\_907_LivePullGL\`  Binary: `<demos>\FFMPEG_Demo\Binary\_907_LivePullGL.exe`
Sibling GDI baseline: `_906_LivePullLab` (see 82), push side: `_905_LivePushLab` (see 81).

## What this demo answers

The pull path can present either through GDI (`_906`, `TBitmap.Canvas.StretchDraw`) or
through the ZEngine OpenGL control `TDrawEngine_OpenGL` in
`<core-lib>\Render\LCL_Opengl\Z.DrawEngine.LCL.OpenGL.pas`.  `_907` is the second variant, and it
draws the whole status panel with `Engine.DrawText` / `Engine.FillBox` inside the GL
canvas, so there is no second widget and no GDI overlay anywhere.

## Measured on this host (1280x800 window, 100 % present scale)

- **decoded** — 24.6 - 25.2 fps
- **presented** — 12.0 - 12.5 fps
- **copy to present raster** — 0.5 - 1.8 ms
- **gl flush (texel traffic)** — 76 - 81 ms
- **gl swap** — 0 - 1.8 ms
- **draw (command build)** — 0.0 - 1.2 ms
- **tile uploads** — 2.0 tiles/frame, convert 0.6-2.6 ms, texture 7.2-9.9 ms, ~72-80 MB/s
- **reconnects** — 0 / 371 frames, exit code 0

GDI baseline on the same machine and the same stream: presented 23.8 - 25.6 fps,
copy 0 - 2.2 ms, blit 0.6 - 3.9 ms.

**So OpenGL is slower here, and the reason is the host, not the demo.**  `glGetString`
reports `GL_RENDERER = GDI Generic`, `GL_VENDOR = Microsoft Corporation`,
`GL_MAX_TEXTURE_SIZE = 1024`.  The display adapter is a virtual display adapter with no
vendor ICD, so every textured quad is filled by Microsoft's software rasterizer.

Scale sweep on one build isolates the fill cost: 100 % -> flush 91.4 ms / 10.1 fps;
70 % -> 68.6 ms / 13.0 fps; 50 % -> 54.7 ms / 16.0 fps.  Fitting that to destination
pixels gives about **11 Mpixel/s** of texture fill, plus roughly 40 ms/frame of fixed
cost that does not scale with the window.  `-noinfo` (no panel text) only removes about
10 ms of it, so text is not the fixed part; the rest is the tile upload measured above.

Consequence for the conclusion the user expected: on a machine with a real ICD the same
code path is GPU fill and the flush number collapses, but on a GPU-less host GDI wins
because `StretchBlt` is an OS-optimised DIB copy and "OpenGL" is a CPU rasterizer.

## Library defects found and fixed (shared file, all in `Z.DrawEngine.LCL.OpenGL.pas`)

1. **Every frame deleted every texture.**  `TilesForRaster` called `ReleaseTextures`
   whenever `IsChanged` was set on an external raster, so the tile grid and all GL
   texture objects were destroyed and rebuilt per frame.  Added
   `TGLPictureTiles.InvalidateTexels` (only clears `Valid`) and call `ReleaseTextures`
   only when `HostToken` changes.  Result: `tiles/frame` went from churn to a stable 2.0.
2. **Upload path reallocated and re-clamped per call.**  `UploadTile` now keeps a
   `Buf`/`BufCapacity` per tile, clamps only the four border rows, uses `Move` for the
   edge rows, branches only inside `for x := 0 to cw-1`, and calls `glTexSubImage2D`
   for same-size updates.  Added `GLStat_UploadConvertMs / GLStat_UploadTexMs /
   GLStat_UploadBytes / GLStat_UploadTiles` and `GLStat_Reset_Uploads`.
3. **`MaxTexture` property read the cache field.**  It is cleared on every context
   recreate, so any caller asking before the first upload got 0 (a first frame logged
   `max texture 0`).  The property now reads the `MaxTextureSize` function.
4. **`DrawText` does not clip, and the demo assumed it did.**  A long RTSP address and a
   driver message were drawn past the panel's right edge (measured: text pixels up to
   x = 1279 in a window whose inner limit is 1264).  The demo now shortens every
   variable-length line with `Fit_Text`, which measures the string through
   `Engine.GetTextSize` (`TDEVec` = `array[0..1]` of `TGeoFloat`, index 0 = x - it is an
   array, not a record with `.x`/`.y`) and appends `..` when it does not fit.  After the
   fix the same measurement reports x = 977..1256 with the same content.

Note for anyone calling the library: `DrawText`'s rectangle is a layout hint, not a
scissor.  Any string whose length comes from the network must be measured first.

Impact: the change touches only the LCL GL presenter picture path.  The library's own
`tests\` directory described in its README is not present in this checkout, so the
80-test suite could not be run; verification is `_907` plus a minimal smoke program
(`<temp>\glsmoke`, text + fill + `CaptureToRaster`).  Cross-demo regression is **not**
covered - stated as a gap, not hidden.

## Traps that cost real time (worth remembering)

- `.lfm` must not set `TabOrder` on `TDrawEngine_OpenGL`: `TOpenGLControl` does not
  publish it, streaming raises, and LCL then shows a **modal** error box.  Unattended
  that is a permanent hang - no window, no log, `EnumWindows` cannot even see the box.
  Diagnosed with `gdb -p <pid> -batch -ex "thread 1" -ex "bt 25"`.
- `RegisterClass` collides with the `Windows` unit -> write `Classes.RegisterClass`.
- `Min`/`Max` are taken by `Windows.Min/Max(LongInt)` -> write `Math.Min`.
- `Application.QueueAsyncCall` rejects a method name passed with `@` (error 4004).
- Screenshotting an LCL window from an unattended session yields black frames
  (`BitBlt` on a non-foreground window, `PrintWindow` empty).  Let the program capture
  its own GL front buffer with `Engine.CaptureToRaster(R, True)` instead.
- A `Format('%d', [Double])` raises, and inside a timer tick that used to kill the
  process silently while the evidence files kept their old timestamps.  Use `%.0f` and
  wrap the tick in `try/except`.

## Operational notes

- `_907` options: `-auto:<sec>`, `-url:<addr>`, `-udp`, `-scale:<10..100>`, `-noinfo`.
- Files written next to the exe: `_907_LivePullGL_run.log`, `_907_LivePullGL_frame.png`.
- Running the exe straight from `<demos>` / `<demos>` hangs `Start-Process`; copy exe + the seven
  FFmpeg DLLs to a local directory first.
## Startup behaviour and the colour markup (round 2, same day)

### Auto-connect on launch

The demo used to call `Start_Play` only from `Auto_Tick`, and `Auto_Tick` only ran when
`-auto:<sec>` was on the command line.  Double-clicking therefore opened a black window
that never connected - the "no reaction" the user reported.  Fixed: `FormCreate` calls
`Start_Play` unconditionally, and `-auto:<sec>` now means "run N seconds, then write the
evidence files and exit".  `Auto_Tick` no longer starts a second worker; it only records
the start time.

The same bug had a second half: every `InvalidateGL` was issued from the decode path, so
a window with no stream was never repainted at all.  `tmrUiTimer` now forces one repaint
every 200 ms (about 5 Hz) while idle.  Measured cost with no source: presented 4.6 fps,
`gl flush` 0 ms - it does not compete with video frames.

### Colour markup inside one DrawText call

`TDrawEngine.DrawText` runs every string through `Get_Cache_Segmention_Text`, so pipe
markers are interpreted even for plain `DrawText`.  Syntax: a pair of `|` holds a Pascal
expression, and `TDrawTextExpressionRunTime` exposes the style fields as variables.

- operators: `c/cr/color/setcolor/rgb/rgba`, `bgr/bgra`, `red/green/blue/alpha`,
  `r/g/b/a`, `size`, `line/boxline`, `box/boxcolor`, `bk_*`; `|r:1.0|`, `|s:12|` work too.
- `||`, `|default|`, `|nil|`, `|null|`, `|origin|` restore the style passed by the caller.
- anything that does not parse is emitted literally, so a typo becomes visible text.
- reference implementations: `Parse_Segmention_TextSet` and `Reg_RT_OpM` in
  `<core-lib>\Render\Z.DrawEngine.pas`.

`_907` wraps values with `Mark_Color`, producing `|color(0.930,0.660,0.260,1.000)|NO SIGNAL||`.

**Trap:** the first version replaced `,` with `.` after `Format('%.3f,...')`, which also
mangled the argument separators into `color(0.930.0.660...)`.  The parser then rejected
the expression and drew the whole marker as text (a screen full of `|color(...)|`).
Set `DefaultFormatSettings.DecimalSeparator := '.'` on a local copy of the settings and
format with it instead of post-processing the string.

**Trap:** `DrawText` does not clip and `Fit_Text` measures strings with `|` wrongly
(invalid runs are dropped when measuring but printed when drawing), so a pipe-separated
hint line overflowed the video area.  Use a normal separator character there.

## Missing DLLs used to kill the process before any window (fixed in the library)

Symptom: copy `_907_LivePullGL.exe` (or `_906_LivePullLab.exe`) alone into an empty
directory and it exits immediately with code **217**, no window, no log, no frame file,
which also made the demo's own "cannot start" screen unreachable.

Root cause, found with `gdb -ex "break fpc_raiseexception"`:

```
#3 SYSUTILS_$$_RAISELASTOSERROR
#4 SYSUTILS_$$_GETLASTOSERROR$$LONGINT
#6 UTF8COMPARETEXT at lazutf8.pas:3589
#8 CLASSES$_$TSTRINGLIST_$__$$_DOCOMPARETEXT (s1='avutil_version', s2='avutil_configuration')
```

`MissingAdd` in `Z.FFMPEG.Loader.inc` deduplicated its list with
`FFmpeg_Missing_Functions.IndexOf`, and `TStringList.IndexOf` goes through
`AnsiCompareText`, which in a Windows LCL program ends in `lazutf8.UTF8CompareText` and
calls `RaiseLastOSError`.  The first `BindAll` pass runs inside unit initialisation, before
the LCL locale support is up, so every failed symbol raised `EOSError 6` (invalid handle)
from our own initialisation.  With the DLLs present nothing is missing during that pass,
which is why the same binary ran fine there.

Fix: dedupe with a byte-wise `CompareText` loop (`Missing_Has`).  Entry point names are
ASCII, so locale collation was never needed.  After the fix, an empty directory starts
normally and shows the "CANNOT START / ffmpeg DLLs are missing beside the exe" screen
(`exit code 2`), and `_906` shows `ffmpeg DLL missing` in its status label.

Lesson for other units: `TStringList.IndexOf` / `AnsiCompareText` / `AnsiCompareStr` at
initialisation time are not safe in LCL programs on this platform.  Use `CompareText`.
