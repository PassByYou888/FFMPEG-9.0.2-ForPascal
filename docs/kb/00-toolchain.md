# Toolchain, and two real environment defects

Verified on 2026-11-27 on Win11-TestHost (Windows, local shell = PowerShell 7).

## Layout

- **`<core-lib>`** — Z library moved to the network share `\\fileserver\CoreLibrary` (DriveType 4). Root holds Z.Core.pas, Z.Define.inc, Z.MD5_64.obj, ...
- **`<core-lib>\Render`** — 220 units, includes Z.MemoryRaster.pas
- **`<core-lib>\ObjectData`** — 33 units, includes Z.ZDB2.pas (required by Z.MemoryRaster)
- **`<core-lib>\h264`, `<core-lib>\h265`** — native Pascal codecs used by Reader's PasH264 helpers
- **`<core-lib>\ffmpeg`** — the old 4.0 based units being ported
- **`<core-lib>\ffmpeg_new`** — new units
- **`<Lazarus>\fpc\3.2.2\bin\x86_64-win64\fpc.exe`** — FPC 3.2.2
- **`<Lazarus>\lazbuild.exe`** — Lazarus lazbuild

## Defect 1 - FPC cannot use the share root as a unit search path

Symptom (minimal reproduction, no project files involved):

```
fpc -Mdelphi -FuX:\ p3.pas
p3.pas(3,6) Fatal: Can't find unit Z.FPC.GenericList used by p3
```

while `-FuX:\Render` finds units normally, and

```
cd <core-lib>\ ; fpc -Mdelphi Z.Core.pas
15499 lines compiled        <- works, Z.FPC.GenericList found via cwd
```

Tried and failed: `-FuX:\`, `-FuX:/`, `-FuX:\.`, `-FuX:\Render\..`,
`-Fu..\..\..` (relative to the share root), `-Fu\\fileserver\CoreLibrary`,
`-Fu//fileserver/CoreLibrary`. All identical failure. A directory junction to the
root cannot be created: `mklink /J` refuses, the volume is a network share
("Local NTFS volumes are required").

Consequence: root level units (Z.Core, Z.Status, Z.ListEngine, ...) are
unreachable for FPC through any search path.

## Defect 2 - FPC 3.2.2 dies when reusing PPUs across compiler invocations

```
fpc -Mdelphi -FU<dir> Z.ListEngine.pas      (after Z.UnicodeMixedLib.pas was
                                             compiled earlier into <dir>)
Compiling Z.MD5.pas
Z.UnicodeMixedLib.pas(890,15) Fatal: Internal error 200611031
```

`Z.UnicodeMixedLib.pas:890` is the `implementation` keyword. The same unit
compiles cleanly (151,319 lines) when the output directory is emptied first or
when the whole dependency closure is compiled in a single invocation.
Lazarus reports the softer variant of the same problem:

```
Recompiling Z.Status.Exception_Helper, checksum changed for ...\Z.Status.ppu {impl}
Fatal: (10022) Can't find unit Z.Status.Exception_Helper used by Z.Status
```

meaning the PPU set is considered stale and FPC then wants the *source* of a
circular implementation dependency. So prebuilt PPUs are not a usable solution
here; sources must be visible.

## Workaround actually in use: a refreshed source mirror

`ffmpeg_test/tools/sync_zsrc.ps1` copies root level `*.pas`, `*.inc`, `*.obj`
and `*.res` (98 files) from `<core-lib>` into `<core-lib>\ffmpeg_new\zsrc`. Projects then use
relative paths only:

```xml
<IncludeFiles Value="$(ProjOutDir);../../zsrc"/>
<OtherUnitFiles Value="../../zsrc;../../../Render;../../../h264;../../../ObjectData"/>
```

Verified: `base_probe` builds with lazbuild and runs, printing
`base_probe failures=0`, exit code 0. Compiling the real units from `<core-lib>\Render`
works against the mirror.

Trade-offs, stated openly:

* the mirror can go stale - run `sync_zsrc.ps1` before every build (it is cheap
  and always overwrites);
* error messages point at `zsrc\...` instead of `<core-lib>`; the content is
  byte-identical because the script copies, never edits;
* only root level units are mirrored. Sub directories are searched directly,
  so nothing else is duplicated.

## Build recipe used for every project

1. `& <core-lib>\ffmpeg_new\ffmpeg_test\tools\sync_zsrc.ps1` (refresh mirror)
2. `lazbuild <project>.lpi` from the project directory
3. run `bin\<program>.exe` and check the exit code

Notes:

* `lazbuild` passes `-MObjFPC` even when the `.lpi` says
  `<SyntaxMode Value="Delphi"/>`, therefore every source file sets its own
  `{$MODE DELPHI}` at the top. This is why the units compile as Delphi mode.
* An output directory that does not exist yet makes FPC abort with
  `Compilation raised exception internally` / `I/O error: File not open`
  at the end of the file. Always create the output directory first
  (lazbuild does this for its own `build`/`bin`).
* On this share a single `Can't create object file ... (error code: 5)` was
  observed once and a clean rebuild of the `build` directory fixed it. It is
  transient I/O on the SMB share, not a source problem; if it repeats, rebuild
  the output directory instead of chasing the code.
