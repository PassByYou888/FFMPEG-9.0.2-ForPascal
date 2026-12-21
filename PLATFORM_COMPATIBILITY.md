# FFMPEG-9.0.2-ForPascal 平台、编译器与兼容性统一规范

> 适用项目：`FFMPEG-9.0.2-ForPascal`（GitHub：`PassByYou888/FFMPEG-9.0.2-ForPascal`）
> 规范版本：Z 系 GitHub 开源项目《平台与编译器兼容性统一规范》v1.0（2026-12-21）
> 整理基线：`main` 分支提交 `21cbb1f`（整理前 HEAD）；证据来自仓库 README、`docs/`、`THIRD_PARTY_NOTICES.md` 与本次文件扫描。

## 1. 规范摘要

- 项目定位：Object Pascal 绑定库 + 多平台预编译 FFmpeg 9.0.2 共享库
- 实现语言：Object Pascal（Delphi 模式；绑定单元带 `{$MODE DELPHI}`）
- 已验证平台与编译器：见第 3 节（只列仓库有记录者）。
- 源码设计或可移植目标：1 条，见第 4 节。
- 明确不支持或未实测：2 条，见第 4 节。
- 统一结论：Pascal 绑定层在 FPC 3.2.2 与 Delphi 13 Win64 上编译验证；预编译库 5 个目标运行验证、5 个目标仅结构验证。

## 2. 兼容性分级图例

- L1 运行级验证：已在目标 OS/CPU 上编译并实际运行测试、演示或自测通过。
- L2 编译级验证：已在目标 OS/CPU 上编译链接通过，但未运行或仅少量运行。
- L3 源码可用、未记录实测：源码或构建脚本面向该目标，但仓库内没有可核实的构建/运行记录；对外不宣称已支持。
- L4 明确不支持/不适用：编译期拒绝、文档明确不支持或不在项目职责范围。

## 3. 已验证环境

- Pascal 绑定单元：原始移植使用 FPC 3.2.2 与 Delphi 13 Win64 验证编译；本仓库 `docs/kb/` 记录 ABI 表面与已知平台缺口。
- 预编译运行时验证：Windows x64（win64 官方 full build）、Windows x86（win32，WOW64）、Linux x86_64（Debian 13.5，glibc 2.17 基线）、FreeBSD x86_64（FreeBSD 15.1）、macOS x86_64（macOS 10.13.6）。

## 4. 源码设计目标、未验证平台与不支持项

源码设计或可移植目标：

- Windows ARM64（winarm64）、Linux ARM64（linux-arm64）、Linux LoongArch64（linux-loongarch64，glibc 2.36 基线）、macOS ARM64（macos-arm64，11.0+）、Android ARM64（android-arm64，API 21+，NDK r27c clang）：随包提供，但只做结构验证。

未验证或明确不支持：

- 未在真实硬件上运行的五套预编译目标；未列入的 OS/CPU/ABI 组合。
- 与 FFmpeg 9.0.2 ABI 不匹配的其他 FFmpeg 主版本。

## 5. 编译器、语言模式与构建链

- 目标为 FPC 3.2.2（Lazarus）与 Delphi 13；未声明兼容更早的 Delphi/FPC 版本。
- 绑定单元依赖 Z 核心单元（`Z.Core`、`Z.PascalStrings`、`Z.MemoryRaster`、`Z.ZDB2.*` 等），编译时必须把对应 Z 核心源码加入单元搜索路径。
- 动态加载七个共享库：avutil 61、avcodec 63、avformat 63、avfilter 12、avdevice 63、swscale 10、swresample 7；不静态链接。

## 6. 运行时与外部依赖

- 目标系统需提供与 FFmpeg 9.0.2 匹配的七个动态库；`Load_ffmpeg(dir)` 按依赖顺序加载，部分部署时 `FFMPEGOK()` 仅在 avutil/avcodec/avformat 可用时为真。
- 播放器单元可依赖 BASS 音频输出；预编译包可能带额外外部编解码器。

## 7. 兼容性边界与已知限制

- “结构验证”只核对架构、SONAME/install name、导出表与 228 个绑定符号，不等于目标硬件运行验证。
- `win64.7z` 为第三方 gyan.dev 构建；其余九个目标为仓库自建包，预编译产物与仓库源码构建并非同一许可路径。
- 硬件加速探测与流推送能力取决于目标平台 FFmpeg 构建与驱动，README 未承诺所有目标可用。

## 8. 构建与验证入口

- 把绑定单元所在目录与 Z 核心单元加入 FPC/Lazarus 或 Delphi 单元搜索路径。
- 运行时先解压对应平台预编译包，再调用 `Load_ffmpeg('prebuilt\win64')`（或其他平台目录）。
- 校验预编译包可使用 `prebuilt/SHA256SUMS.txt`。

## 9. 复核记录与维护规则

- 本文件整理日期：2026-12-21；整理前基线提交：`21cbb1f`。
- 本次整理只新增说明文档，不改动源码、工程文件或构建脚本，不把 L2/L3 结论升级为运行级验证。
- 若在目标平台完成真实运行验证，请补充：OS 与版本、CPU 架构、编译器与版本、构建命令、运行或自测结果、日期，再把相应目标从 L2/L3 上调。
- 新增目标平台、编译器版本或条件编译分支时，须同步更新本文件与 README；若只记录理论可移植性，必须明确标注 L3 而非“已支持”。
