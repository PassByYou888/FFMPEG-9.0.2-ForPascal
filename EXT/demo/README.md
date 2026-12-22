# EXT demos — FFmpeg 9.0.2 binding + Z extension stack

The demos in this folder exercise the root FFmpeg 9.0.2 Pascal binding together
with the Z extension stack in `EXT\lib` (Z core, raster/AGG drawing, H.264/H.265
Pascal codecs, MiniAudio). They were collected from the author's working demo
folders and are published under GPL-3.0-or-later (see `EXT\LICENSE` and
`EXT\THIRD_PARTY_NOTICES.md`).

## Folder layout

- `lazarus\` — 11 Lazarus / FPC 3.2.2 projects, the shared page kit in
  `lazarus\Common\`, and the `lazarus\pmmake.pms` build script.
- `delphi\` — 5 Delphi 13 (Win64) projects.
- `screenshots\` — 11 q50 JPEG screenshots of the Lazarus demos (one per
  project; the full gallery is in the root `README.md`).

## Building the Lazarus / FPC projects

Compiler used: FPC 3.2.2 (x86_64-win64) with Lazarus 4.x / lazbuild.

From the repository root:

```
pmmake EXT\demo\lazarus\pmmake.pms --build --mode=Release
```

`pmmake` discovers every `.lpi` under `lazarus\`, corrects its search paths,
builds in Release mode and writes the executables to `EXT\demo\lazarus\Binary\`.
Intermediate units go to `EXT\demo\lazarus\Temp\`. Both folders are build
outputs and are ignored by git.

Each `.lpi` already carries the unit search path relative to its own folder:
`..;..\Common;..\..\..\lib;..\..\..\..` — i.e. the demo folder, the shared kit,
`EXT\lib` and the repository root (FFmpeg binding units). The projects can also
be opened and built directly in Lazarus; `_907_LivePullGL` additionally needs
the `LazOpenGLContext` package.

## Building the Delphi projects

Compiler used: Delphi 13 (dcc64, Win64).

From each project folder (`EXT\demo\delphi\<project>`):

```
dcc64 -B -Q -M "-NSSystem;Xml;Data;Datasnap;Web;Soap;System.Win;Winapi;Vcl;FMX" ^
      "-U..\..\..\lib;..\..\..\.." "-I..\..\..\lib;..\..\..\.." ^
      "-NU..\Temp\dcu\<project>" "-E..\Binary" <project>.dpr
```

The Delphi IDE can also build the `.dproj` files after adding
`EXT\lib` and the repository root to the project's unit search path.
`Temp\` and `Binary\` are build outputs and are ignored by git.

## Runtime notes

- Put the FFmpeg 9.0.2 shared libraries (from the release archives under
  `prebuilt/` on GitHub Releases) beside the executable. `_900`–`_903` also
  compare against the native libx264 / libx265 entries of the w64 full build.
- The demo media rules avoid absolute paths: media files are read from beside
  the executable.
  - `_176_ffmpeg_miniaudio_VideoPlayer` plays `<exe name>_video.mp4`.
  - `_177_ffmpeg_miniaudio_LiveStream` reads the source URL from
    `<exe name>_url.txt`.
  - `_178_ffmpeg_miniaudio_MoviePlayer` reads the file name from
    `<exe name>_media.txt`.
  - `_904_SeekDirectLab` certifies `<exe name>_data.mp4`.
  - `_905_LivePushLab` / `_906_LivePullLab` / `_907_LivePullGL` use an RTMP or
    RTSP address; `_905` can run unattended with `-auto:<seconds>`, and
    `_906` / `_907` / other labs accept `--auto` / `--ui-shot` switches
    documented at the top of their `.lpr` files.

## Lazarus / FPC demos (11)

- **`_900_FFmpegVsPascalCodec`** — Codec compare lab: encodes 60 identical
  frames at one QP index through libx264/libx265 (FFmpeg) and Z.H264/Z.H265
  (Pascal) in six lanes and compares bytes, time and decoded PSNR.
- **`_901_VclRenderEncodeLab`** — Render → encode → decode lab: 48 software
  rendered frames at 480×272 are pushed through five encoder lanes, every file
  is decoded back and scored (report page + optional `-ui` experiment window).
- **`_902_DecodePlaybackLab`** — Decode playback lab: decodes four encode
  variants, keeps all frames in memory and offers play, pause, step, scrub and
  split / blink / diff / error / tri comparison views with live PSNR.
- **`_903_SeekIndexLab`** — Seek index lab: certifies random access by asking
  the file for every frame by its own timestamp and comparing the returned
  picture with the sequential reference (300/300 in the shipped screenshot).
- **`_904_SeekDirectLab`** — Direct-seek lab (Lazarus port of the Delphi FMX
  `_904_SeekIndexFMX`): the same 300-seek certification rendered as an adaptive
  single page for `<exe>_data.mp4`.
- **`_905_LivePushLab`** — Live push lab: publishes a generated H.264 test
  picture to an RTMP/RTSP server through `Z.FFMPEG.Pusher.pas`.
- **`_906_LivePullLab`** — Live pull lab: receives the RTMP/RTSP stream pushed
  by `_905` with `Z.FFMPEG.Reader.pas`, showing measured fps, decode time,
  reconnects and the last error.
- **`_907_LivePullGL`** — Live pull + OpenGL presentation: same receiver as
  `_906`, but the decoded frame becomes a `TDrawEngine_OpenGL` texture and the
  overlay is drawn by the same GL engine.
- **`_176_ffmpeg_miniaudio_VideoPlayer`** — Video player on
  `Z.FFMPEG.Player3` with MiniAudio (WASAPI) audio output and the Z draw engine
  for the picture.
- **`_177_ffmpeg_miniaudio_LiveStream`** — Live stream player on
  `Z.FFMPEG.Player3` + MiniAudio with reconnect and realtime/no-sound options.
- **`_178_ffmpeg_miniaudio_MoviePlayer`** — Movie player on `Z.FFMPEG.Player3`
  + MiniAudio: audio-master clock, pause / stop / seek, queue and drift stats.

## Delphi demos (5)

- **`_900_FFmpegVsPascalCodec`** — Delphi twin of the codec compare lab (FMX).
- **`_901_VclRenderEncodeLab`** — VCL render → encode → decode lab.
- **`_902_DecodePlaybackLab`** — FMX decode playback lab.
- **`_903_SeekIndexLab`** — VCL seek index lab.
- **`_904_SeekIndexFMX`** — FMX direct-seek lab; its single-page logic was
  ported to the Lazarus `_904_SeekDirectLab`.

## Verification status

- FPC 3.2.2 / Lazarus: 11 of 11 projects compile (Release mode) through
  `pmmake EXT\demo\lazarus\pmmake.pms --build --mode=Release`.
- Delphi 13 (dcc64, Win64): 5 of 5 projects compile with the command above.
- Compilation is the gate for this EXT import; the shipped screenshots were
  captured from the original demo runs before collection.