# 84 - FFmpeg 9.0.2 prebuilt shared libraries for ten targets (2026-12-18)

Deliverable: `<core-lib>\ffmpeg\prebuilt\` (see its `README.md` and `SHA256SUMS.txt`).
Scope: shared libraries matching the 9.0.2 ABI majors (avutil 61 / avcodec 63 /
avformat 63 / avfilter 12 / avdevice 63 / swscale 10 / swresample 7) for every
platform class this workspace targets. Official 9.0.2 shared builds were used
where they exist; the rest were cross-compiled from the n9.0.2 source tarball.

## 1. Official availability survey

- **gyan.dev Windows builds** — **win64 available**: `ffmpeg-9.0.2-full_build-shared-win64.7z` (59,758,994 bytes, SHA256 `4d2060a8b34a940aa47d785142055bb92a63053781e55f2ace4546edd519a8f5`), GPL v3, source commit `946fcce07b`, `av_version_info = 9.0.2-full_build-www.gyan.dev`. No 32-bit or ARM64 shared package.
- **BtbN/FFmpeg-Builds** — no 9.0.2 tag at the time of the survey (9.1 / n8.1 / master only)
- **macOS official downloads** — CLI binary only, no shared dylib package
- **Linux distributions** — system packages are older/different ABI majors; not used

So only `win64/` is the official package, copied untouched from its `bin/`
directory. Everything else is built from `<core-lib>\ffmpeg\downloads\src\FFmpeg-n9.0.2`
tree SHA256 `6e374ed621e48faa40639307dff48ba6fe574a509977956d2cce9669b7cc27e9`.

## 2. What is shipped

- **`win64`** — Files: 7 `*-<major>.dll`; Origin: official gyan.dev, unmodified; Runtime verification: **PASS** native Windows x64
- **`win32`** — Files: 7 `*-<major>.dll`; Origin: zig cc i686-windows-gnu; Runtime verification: **PASS** on Windows x64 via WOW64
- **`winarm64`** — Files: 7 `*-<major>.dll`; Origin: zig cc aarch64-windows-gnu; Runtime verification: structure + exports only
- **`linux64`** — Files: 7 `lib*.so.<major>`; Origin: zig cc x86_64-linux-gnu; Runtime verification: **PASS** on Debian 13.5 x86_64 (192.0.2.90)
- **`linux-arm64`** — Files: 7 `lib*.so.<major>`; Origin: zig cc aarch64-linux-gnu; Runtime verification: structure + exports only
- **`linux-loongarch64`** — Files: 7 `lib*.so.<major>`; Origin: zig cc loongarch64-linux-gnu; Runtime verification: structure + exports only
- **`freebsd-x64`** — Files: 7 `lib*.so.<major>`; Origin: zig cc x86_64-freebsd; Runtime verification: **PASS** on FreeBSD 15.1 x86_64 (192.0.2.105)
- **`macos-x64`** — Files: 7 `lib*.<major>.dylib`; Origin: zig cc x86_64-macos.10.13; Runtime verification: **PASS** on macOS 10.13.6 Mac mini (192.0.2.146)
- **`macos-arm64`** — Files: 7 `lib*.<major>.dylib`; Origin: zig cc aarch64-macos.11.0; Runtime verification: structure + exports only
- **`android-arm64`** — Files: 7 unversioned `lib*.so`; Origin: Android NDK r27c clang, API 21; Runtime verification: structure + exports only

All self-built directories link libx264 0.164.x statically into `libavcodec`
(`--enable-gpl --enable-libx264`); there is no separate x264 DLL/dylib.
They do not include libx265 or other external codecs. The official `win64`
full build does include libx265 and other external codecs. `LICENSE.txt` is
the GPL v3 text copied from the official package.

ELF directories were stripped with `llvm-strip --strip-unneeded`
(e.g. linux64 110 MB -> 22 MB); no ELF library contains a `TEXTREL` entry.
macOS dylibs are tiny already and carry no debug sections.
`SHA256SUMS.txt` covers all 70 libraries plus `LICENSE.txt` and `README.md`.

## 3. Build recipe shared by the cross targets

All builds ran on Windows (TestHost-2) under Git bash; the shell scripts and
build trees lived in `<temp>\ff` and were removed after the task.

1. **Source**: copy the n9.0.2 tree to a short ASCII path (`/d/Temp/ff/src`).
2. **Toolchain wrappers**: `gen_tc.sh` generated `<prefix>{gcc,g++,ar,ranlib,nm,strip,strings,dlltool}`
   wrappers in `<temp>\ff\tc\<target>\` calling
   `<workspace>\zig.exe cc -target <triple>`.
   `<ProgramFiles>\LLVM\bin\llvm-nm.exe` replaces `zig nm`, which does not
   exist in zig 0.17.0.
3. **pkg-config shim**: FFmpeg only needs libx264; the shim answers
   `--exists/--cflags/--libs libx264` from `X264_PREFIX` with
   `-L$p/lib -lx264 -lm -pthread`.
4. **libx264**: `x264/configure --host=<triple> --cross-prefix=... --prefix=...
   --enable-static --enable-pic --disable-cli --disable-asm --disable-opencl
   --disable-bashcompletion`, then `mingw32-make`.
   An empty `.depend` is created first because Windows' 32,767-character
   command-line limit breaks x264's generated dependency line.
5. **FFmpeg**: common flags
   `--enable-shared --disable-static --disable-programs --disable-doc
   --enable-network --enable-gpl --enable-libx264`, plus per-target flags:

- **win32** — `--target-os=mingw32 --arch=x86 --cpu=i686 --disable-asm`
- **winarm64** — `--target-os=mingw32 --arch=aarch64 --disable-asm`
- **linux64** — `--target-os=linux --arch=x86_64 --cpu=x86_64 --disable-x86asm`
- **linux-arm64** — `--target-os=linux --arch=aarch64`
- **linux-loongarch64** — `--target-os=linux --arch=loongarch64`
- **freebsd-x64** — `--target-os=freebsd --arch=x86_64 --cpu=x86_64 --disable-x86asm`
- **macos-x64** — `--target-os=darwin --arch=x86_64 --cpu=x86_64 --disable-asm --install-name-dir=@loader_path`
- **macos-arm64** — `--target-os=darwin --arch=aarch64 --disable-asm --install-name-dir=@loader_path`
- **android-arm64** — `--target-os=android --arch=aarch64 --enable-cross-compile` (NDK r27c)

`--disable-asm` / `--disable-x86asm` is required on the x86 targets because
the Windows cross environment has no yasm/nasm for FFmpeg's own assembly.
The build outputs to a separate directory per target; no object file is
written next to the source.

## 4. Pitfalls found and fixed during the build

1. **FFmpeg `--cpu` name is `x86_64`, not `x86-64`.** configure failed on
   linux64/macOS/FreeBSD until corrected.
2. **zig's bundled glibc headers lack `<sys/sysctl.h>`.** configure still
   defines `HAVE_SYSCTL 1` for Linux targets; the build then failed compiling
   `libavutil/file.c`. The build script rewrites `#define HAVE_SYSCTL 0` in
   `config.h` for `--target-os=linux` only. FreeBSD legitimately keeps 1.
   Android, macOS and Windows do not use this path.
3. **zig on Windows resolves `-lfoo` for LLD into `-l:<system-root>`**, where the drive
   colon is invalid. The ELF wrappers expand `-L`/`-l` pairs to explicit library
   paths and set `MSYS2_ARG_CONV_EXCL='-Wl,-rpath-link=*'` so MSYS does not
   turn colon-separated rpath-link lists into Windows paths.
4. **zig 0.17.0 has no `zig nm`.** Toolchain wrappers use `llvm-nm.exe` from
   the installed LLVM.
5. **LLD rejects MinGW flags `-m32`, `--large-address-aware`,
   `--dynamicbase`, `--nxcompat`, `--tsaware`**; the Windows wrappers filter
   them out for the zig/lld link step. Without this, win32/winarm64 links fail.
6. **Android libx264 link needed `-lm -pthread` after `-lx264`** in the
   pkg-config shim; otherwise configure's x264 link test failed on `exp/log`.
7. **FreeBSD libavcodec link failed with `R_X86_64_64 cannot be used against
   local symbol`** in `analyse-8.o` (x264). The static libx264 had been built
   without `-fPIC`. Rebuilding x264 with `--enable-pic` and re-running make
   in the existing FreeBSD build directory fixed it; all other targets linked
   cleanly and have no `TEXTREL`.
8. **macOS dylibs need `--install-name-dir=@loader_path`.** zig's default
   absolute install names make `dlopen` depend on the build path; with
   `@loader_path` the directory is relocatable (confirmed with `otool -L` on
   the Mac mini and a real `loadtest_posix` run).
9. **Windows make command-line limit** (see libx264 `.depend` above).
10. **Runtime directory separation**: all outputs were built into
    `<temp>\ff\build-<name>`; the final libraries were copied to
    `<core-lib>\ffmpeg\prebuilt\<name>` only after verification.

## 5. Verification performed

Symbol surface: parse the 228 `Bind(...)` names from
`Z.FFMPEG.Bind.inc`, map them to the seven libraries, and check each target's
export table (`llvm-readobj --coff-exports` on PE, `llvm-nm -D` on ELF/Mach-O;
Mach-O strips the leading underscore). All ten directories are **PASS 228/228,
0 missing**.

Runtime smoke test: `loadtest.c` (LoadLibrary on Windows) and
`loadtest_posix.c` (`dlopen` in loader dependency order) open all seven
libraries, print `av_version_info`, check `avcodec_version >> 16 == 63`, find
the `h264` decoder and the `libx264` encoder. Results:

- **win64** — Host / method: TestHost-2 Windows x64, `loadtest-win64.exe`; Result: PASS: `9.0.2-full_build-www.gyan.dev`, h264=yes, libx264=yes
- **win32** — Host / method: TestHost-2 Windows x64, `loadtest-win32.exe` (WOW64); Result: PASS: `9.0.2`, h264=yes, libx264=yes
- **linux64** — Host / method: Debian 13.5 x86_64 (192.0.2.90), cc + `-ldl`; Result: PASS: `9.0.2`, h264=yes, libx264=yes
- **macos-x64** — Host / method: macOS 10.13.6 (192.0.2.146), clang; Result: PASS: `9.0.2`, h264=yes, libx264=yes; `otool -L` shows `@loader_path` refs
- **freebsd-x64** — Host / method: FreeBSD 15.1 x86_64 (192.0.2.105), clang, `-ldl`; Result: PASS: `9.0.2`, h264=yes, libx264=yes

Verified structurally only (no matching hardware or emulator was used here):
`winarm64`, `linux-arm64`, `linux-loongarch64`, `macos-arm64`, `android-arm64`.
For these, architecture (`llvm-readobj` / `llvm-nm`), SONAME or install name,
all 228 bind exports, DT_NEEDED closure (Android: libc/libm/libz/libdeps only)
and the presence of the libx264 codec strings were confirmed. They must not be
described as runtime-tested until executed on such a host.

Platform baselines recorded from symbols: Linux x64 / arm64 refer to glibc
symbols up to `GLIBC_2.17`; Linux LoongArch64 up to `GLIBC_2.36` (zig's
default baseline for that target); macOS targets are 10.13 (x64) / 11.0
(arm64); Android is API 21; FreeBSD binaries depend only on `libc.so.7`,
`libm.so.5`, `libthr.so.3` and each other.

## 6. Loader compatibility

`Z.FFMPEG.Loader.inc` names match the shipped files without modification:
Windows `<lib>-<major>.dll`, macOS `lib<lib>.<major>.dylib`, Linux/FreeBSD
`lib<lib>.so.<major>` (with fallback to unversioned `lib<lib>.so`), Android
`lib<lib>.so`. Point `Load_ffmpeg('<core-lib>\ffmpeg\prebuilt\<platform>')` at the
directory; no PATH/DYLD_LIBRARY_PATH change is needed because macOS install
names are `@loader_path` and ELF SONAMEs are the file names in the same
directory.

Open gaps: no runtime execution on ARM64 Windows/Linux/macOS, LoongArch64 or
Android; self-built directories omit libx265 and other optional external
codecs present in the official win64 full build; no iOS or 32-bit Linux/Android
targets were requested or produced.