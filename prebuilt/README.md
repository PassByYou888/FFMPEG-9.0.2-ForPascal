# FFmpeg 9.0.2 prebuilt shared libraries

Ready-to-load shared libraries for `Z.FFMPEG.Loader.inc` on ten targets.
`Load_ffmpeg(dir)` can point at any platform subdirectory; the file names match
the loader's naming rules exactly.

ABI majors (all 9.0.2 builds): avutil 61, avcodec 63, avformat 63, avfilter 12,
avdevice 63, swscale 10, swresample 7.

## Directory layout

- **`win64/`** — Windows x86_64. Origin: official gyan.dev `full_build-shared` 9.0.2. Runtime check: PASS on Windows x64 (native). Files: `avcodec-63.dll`, `avdevice-63.dll`, `avfilter-12.dll`, `avformat-63.dll`, `avutil-61.dll`, `swresample-7.dll`, `swscale-10.dll`
- **`win32/`** — Windows x86 (i686). Origin: built here (zig cc 0.17.0, mingw32). Runtime check: PASS on Windows x64 (WOW64). Files: same 7 DLL names
- **`winarm64/`** — Windows AArch64. Origin: built here (zig cc 0.17.0, mingw32). Runtime check: structure only (no ARM64 Windows host). Files: same 7 DLL names
- **`linux64/`** — Linux x86_64. Origin: built here (zig cc 0.17.0, glibc 2.17 baseline). Runtime check: PASS on Debian 13.5 x86_64. Files: `libavcodec.so.63`, `libavdevice.so.63`, `libavfilter.so.12`, `libavformat.so.63`, `libavutil.so.61`, `libswresample.so.7`, `libswscale.so.10`
- **`linux-arm64/`** — Linux AArch64. Origin: built here (zig cc 0.17.0, glibc 2.17 baseline). Runtime check: structure only. Files: same versioned `.so` names
- **`linux-loongarch64/`** — Linux LoongArch64. Origin: built here (zig cc 0.17.0, glibc 2.36 baseline). Runtime check: structure only. Files: same versioned `.so` names
- **`freebsd-x64/`** — FreeBSD 15 x86_64. Origin: built here (zig cc 0.17.0). Runtime check: PASS on FreeBSD 15.1 x86_64. Files: same versioned `.so` names
- **`macos-x64/`** — macOS x86_64 (10.13+). Origin: built here (zig cc 0.17.0). Runtime check: PASS on macOS 10.13.6 (Mac mini). Files: `libavcodec.63.dylib`, `libavdevice.63.dylib`, `libavfilter.12.dylib`, `libavformat.63.dylib`, `libavutil.61.dylib`, `libswresample.7.dylib`, `libswscale.10.dylib`
- **`macos-arm64/`** — macOS AArch64 (11.0+). Origin: built here (zig cc 0.17.0). Runtime check: structure only. Files: same `.dylib` names
- **`android-arm64/`** — Android AArch64 (API 21+). Origin: built here (NDK r27c clang, target API 21). Runtime check: structure only. Files: `libavcodec.so`, `libavdevice.so`, `libavfilter.so`, `libavformat.so`, `libavutil.so`, `libswresample.so`, `libswscale.so`

"PASS" means the matching directory was uploaded to a real machine and
`loadtest_posix` / `loadtest-win` opened all seven libraries in dependency order,
read `av_version_info = 9.0.2`, found the `h264` decoder and the `libx264`
encoder. "structure only" means architecture, SONAME/install name, export table
and the 228-symbol binding surface were verified on this host; no hardware of
that class was available to execute them.

## Origin and license

* `win64/` is the unmodified `bin/` directory of
  `ffmpeg-9.0.2-full_build-shared-win64.7z` from
  <https://www.gyan.dev/ffmpeg/builds/> (package SHA256
  `4d2060a8b34a940aa47d785142055bb92a63053781e55f2ace4546edd519a8f5`,
  source commit `946fcce07b`, GPL v3, reports
  `9.0.2-full_build-www.gyan.dev`). It is a full build: libx264, libx265 and
  many other external codecs are present.
* Every other directory was compiled from the FFmpeg n9.0.2 source tarball in
  `../downloads/src/FFmpeg-n9.0.2` (tree SHA256
  `6e374ed621e48faa40639307dff48ba6fe574a509977956d2cce9669b7cc27e9`) with
  `--enable-gpl --enable-libx264`; libx264 0.164.x is linked statically into
  `libavcodec`. Their `av_version_info` is `9.0.2`. These builds do **not**
  contain libx265 or other external codecs.
* `LICENSE.txt` is the GPL v3 text shipped in the official 9.0.2 package.
  The self-built directories are GPL (not LGPL) because of `--enable-gpl` and
  libx264.

## Build summary (self-built targets)

All self-built targets used the same FFmpeg configure base:

```
--enable-shared --disable-static --disable-programs --disable-doc
--enable-network --enable-gpl --enable-libx264
```

with the compiler toolchain wrappers for the target, `--pkg-config` pointing
at a tiny shim returning the static libx264 prefix, and `--host-cc` pointing at
the host zig cc. libx264 was configured with `--enable-static --enable-pic
--disable-cli --disable-asm --disable-opencl`.

Target-specific additions:

- **win32**: `--target-os=mingw32 --arch=x86 --cpu=i686 --disable-asm`
- **winarm64**: `--target-os=mingw32 --arch=aarch64 --disable-asm`
- **linux64**: `--target-os=linux --arch=x86_64 --cpu=x86_64 --disable-x86asm`
- **linux-arm64**: `--target-os=linux --arch=aarch64`
- **linux-loongarch64**: `--target-os=linux --arch=loongarch64`
- **freebsd-x64**: `--target-os=freebsd --arch=x86_64 --cpu=x86_64 --disable-x86asm`
- **macos-x64**: `--target-os=darwin --arch=x86_64 --cpu=x86_64 --disable-asm --install-name-dir=@loader_path` (min 10.13)
- **macos-arm64**: `--target-os=darwin --arch=aarch64 --disable-asm --install-name-dir=@loader_path` (min 11.0)
- **android-arm64**: `--target-os=android --arch=aarch64 --enable-cross-compile` (NDK r27c, API 21)

Notes:

* macOS dylibs use `@loader_path` install names, so the whole directory can be
  copied anywhere and opened by `dlopen` without `DYLD_LIBRARY_PATH`.
* Android `.so` files carry SONAME `libav*.so` and need only `libc`, `libm`,
  `libz` (and each other); no versioned file names are used.
* ELF `.so` files were stripped with `llvm-strip --strip-unneeded`; no
  `TEXTREL` is present in any shipped ELF library.
* FreeBSD needed libx264 rebuilt with `--enable-pic`; the first link failed in
  `analyse-8.o` with `R_X86_64_64 cannot be used against local symbol`.

## Verification

* Symbol check: all 228 `Bind(...)` entries in `Z.FFMPEG.Bind.inc` resolve in
  the exported tables of the seven libraries for every directory (7/7 files,
  0 missing).
* Record layout check: all 32 ABI records mirrored by the Pascal binding
  (491 fields, including `TAVRational`) match the FFmpeg 9.0.2 C headers on
  every target: field order, offset, `sizeof` and alignment, 0 mismatches.
  The only platform-dependent field is `AVIOContext.checksum` (`TCLong`:
  4 bytes on Windows, 8 on LP64; `AVIOContext` sizeof 200 on win64, 136 on
  win32, 208 on LP64), already modeled by the binding. Details in
  `../docs/kb/85-abi-struct-layout-20261218.md`.
* Runtime smoke test source: `loadtest.c` (Windows, `LoadLibrary`) and
  `loadtest_posix.c` (`dlopen` in loader order).
* Runtime results are in the table above. Not executed on hardware: winarm64,
  linux-arm64, linux-loongarch64, macos-arm64, android-arm64.

## Checksums

`SHA256SUMS.txt` lists SHA-256 hashes of every file in this tree (the 70
libraries, `LICENSE.txt` and this `README.md`), with paths relative to this
directory, in `sha256sum` format. Verify from this directory with
`sha256sum -c SHA256SUMS.txt`.
