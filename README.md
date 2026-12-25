# FFmpeg 9.0.2 for Pascal

> **Z 系开源项目导航**：本项目属于 Z 系开源生态。项目入口 [zpascal.net/capability/ffmpeg-binding.html](https://zpascal.net/capability/ffmpeg-binding.html) · 能力与下载总览 [zpascal.net](https://zpascal.net/) · 桌面工作台 [Z-Studio](https://zpascal.net/zstudio.html) · 开源主页 [GitHub @PassByYou888](https://github.com/PassByYou888) · 问题反馈 [Issues](https://github.com/PassByYou888/FFMPEG-9.0.2-ForPascal/issues)

> 中文版：[README.md](README.md) | English version: [README_en.md](README_en.md)

> **开发理念：以人为本，AI 辅助。** 老张的所有项目都遵循这一原则：没有 AI，人也能胜任并接手继续现有的开发。例如，你可以拿一个仓库的代码，完全脱离 AI 独立继续开发，只依靠源码、文档和常规工程流程；AI 是加速开发的力量，而不是接手项目的门槛。

面向 10 个目标平台的 Pascal 绑定、媒体单元、文档，以及可直接加载的 FFmpeg 9.0.2 共享库。

该绑定是对 FFmpeg 9.0.2 C ABI 的动态加载转写（avutil 61、avcodec 63、avformat 63、avfilter 12、avdevice 63、swscale 10、swresample 7）。没有任何静态链接：应用在运行时用 `Load_ffmpeg(dir)` 加载这 7 个共享库。

---

## 本仓库包含什么

- `Z.FFMPEG.pas` 与 `Z.FFMPEG.*.inc` —— 类型、常量、结构体、7 个 API include 文件、绑定器与加载器。
- `Z.FFMPEG.Writer.pas` —— H.264 / MJPEG 编码器、帧索引、刷新、编解码器选项、硬件回退。
- `Z.FFMPEG.Reader.pas` —— 解复用与解码，带逐流输出、排空、seek 预滚。
- `Z.FFMPEG.ExtractTool.pas` —— 对称的逐流视频与音频抽取。
- `Z.FFMPEG.Player1.pas` / `Z.FFMPEG.Player2.pas` / `Z.FFMPEG.Player3.pas` —— 单流与多流播放器，音频主时钟，BASS 输出。
- `Z.FFMPEG.DataMarshal.pas` —— 把 H.264 片段存入 ZDB2 并支持时间查询。
- `Z.FFMPEG.GPU.pas` 与 `Z.FFMPEG.Pusher.pas` —— 硬件加速探测与推流。
- `docs/` —— 架构说明、API 参考、平台说明以及移植时使用的知识库。
- `EXT/` —— 可选的 **GPL-3.0-or-later** 扩展包：Z 核心、光栅与绘图闭包、Pascal H.264/H.265 编解码器、MiniAudio，以及 16 个带截图的演示（11 个 Lazarus/FPC + 5 个 Delphi）。见 `EXT/README.md`。
- `prebuilt/README.md`、`prebuilt/SHA256SUMS.txt`、`prebuilt/LICENSE.txt` —— 平台说明、校验和以及二进制包的 GPL v3 文本。

10 个 `.7z` 预编译包发布在 [v9.0.2 Release 页面](https://github.com/PassByYou888/FFMPEG-9.0.2-ForPascal/releases/tag/v9.0.2)。它们有意不存入 git 历史；使用它们无需本地构建。

---

## EXT 扩展包

根目录单元仍是 FFmpeg 9.0.2 的纯动态导入绑定。`EXT/` 补上了从导入库走向可播放的媒体应用与可测量实验所需的一切：

- `EXT/lib/` —— 383 个文件的依赖闭包（370 个 Pascal `.pas`/`.inc` 单元、11 个 Win64 COFF `.obj` 目标文件、2 个 `.RES` 位图字体资源）：Z 核心与工具、带 PNG/JPEG/WEBP/JPEG-LS 的 `Z.MemoryRaster`、`Z.Agg.*` 光栅化器、`Z.DrawEngine` 的 LCL OpenGL / LCL Control / VCL / FMX 界面、`Z.FFMPEG.Player1/2/3` 播放器栈依赖、MiniAudio（13 个单元，含 WASAPI/WinMM/CoreAudio/ALSA/AAudio 后端）、BASS API、`Z.h264.*` 与 `Z.h265.*` Pascal 编解码器。
- `EXT/demo/lazarus/` —— 11 个 Lazarus / FPC 3.2.2 演示（`_176`–`_178` Player3+MiniAudio 播放器，`_900`–`_907` 编解码/渲染/解码/seek/直播实验）加共享工具包与 `pmmake.pms`。
- `EXT/demo/delphi/` —— 5 个 Delphi 13（Win64）演示（`_900`–`_903`、`_904_SeekIndexFMX`）。
- `EXT/demo/screenshots/` —— 11 张 q50 JPEG 截图；图集在本 README 末尾。

`EXT/` 以 GPL-3.0-or-later 许可发布（见 `EXT/LICENSE`、`EXT/THIRD_PARTY_NOTICES.md`、`EXT/LICENSES/`）；仓库根目录的绑定仍为 LGPL-2.1-or-later。构建命令、演示说明与验证结果见 `EXT/README.md` 与 `EXT/demo/README.md`；导出配置归档在 `source-data/`。

---

## 预编译共享库

每个发布压缩包解压后是一个平台目录，可直接传给 `Load_ffmpeg`。全部构建都是 FFmpeg 9.0.2，并暴露同样的 7 个库。

- `win64.7z` —— Windows x86_64，官方 gyan.dev `full_build-shared` 9.0.2（含 libx264、libx265 等外部编解码器）。已在 Windows x64 上做运行时验证。
- `win32.7z` —— Windows x86（i686），用 zig cc / mingw32 构建。已在 WOW64 下做运行时验证。
- `winarm64.7z` —— Windows AArch64。仅做结构验证。
- `linux64.7z` —— Linux x86_64，glibc 2.17 基线。已在 Debian 13.5 上做运行时验证。
- `linux-arm64.7z` —— Linux AArch64。仅做结构验证。
- `linux-loongarch64.7z` —— Linux LoongArch64，glibc 2.36 基线。仅做结构验证。
- `freebsd-x64.7z` —— FreeBSD 15 x86_64。已在 FreeBSD 15.1 上做运行时验证。
- `macos-x64.7z` —— macOS x86_64（10.13+）。已在 macOS 10.13.6 上做运行时验证。
- `macos-arm64.7z` —— macOS AArch64（11.0+）。仅做结构验证。
- `android-arm64.7z` —— Android AArch64（API 21+），用 NDK r27c clang 构建。仅做结构验证。

结构验证指在构建主机上检查了架构、SONAME/install name、导出表与 228 个符号的绑定面；这些目标未在对应硬件上实际执行。构建参数、来源与各平台确切结果见 `prebuilt/README.md`。

---

## 加载这些库

```pascal
uses Z.FFMPEG, Z.FFMPEG.Writer, Z.FFMPEG.Reader;

if not Load_ffmpeg('prebuilt\win64') then
  raise Exception.Create(FFmpeg_Load_Log);

WriteLn(av_version_info());   // 例如 9.0.2-full_build-www.gyan.dev
```

`Load_ffmpeg(dir)` 按依赖顺序打开这 7 个库。即使只部署了部分库也仍能得到可用的绑定，但只有 avutil、avcodec 与 avformat 都可用时 `FFMPEGOK()` 才为真。缺失的可选符号会记录在 `FFmpeg_Missing_Functions` 中，而不是中止加载。

---

## 构建

这些单元同时面向 Free Pascal 3.2.2（Lazarus）与 Delphi 13。绑定单元带有 `{$MODE DELPHI}`，因此在两种编译器中行为一致。绑定单元本身只依赖标准 RTL。媒体、播放器与播放器/写入器单元使用 Z 核心单元（`Z.Core`、`Z.PascalStrings`、`Z.MemoryRaster`、`Z.ZDB2.*` 及相关文件）；它们随仓放在 `EXT/lib`，所以把 `EXT/lib` 与仓库根目录一起加入编译器单元路径即可——不需要外部检出。

扩展演示（16 个工程；所有单元路径都相对于本仓库）：

- **Lazarus / FPC 3.2.2** —— 在仓库根目录运行 `pmmake EXT\demo\lazarus\pmmake.pms --build --mode=Release`，或在 Lazarus 中打开任一 `.lpi`。每个工程把 `..;..\Common;..\..\..\lib;..\..\..\..` 列为单元搜索路径，并把可执行文件写到 `EXT\demo\lazarus\Binary\`。
- **Delphi 13 / dcc64 Win64** —— 在每个 `EXT\demo\delphi\<project>` 文件夹中运行 `dcc64 -B -Q -M "-NSSystem;Xml;Data;Datasnap;Web;Soap;System.Win;Winapi;Vcl;FMX" "-U..\..\..\lib;..\..\..\.." "-I..\..\..\lib;..\..\..\.." "-NU..\Temp\dcu\<project>" "-E..\Binary" <project>.dpr`。

原始移植已用 FPC 3.2.2 与 Delphi 13 Win64 验证。`docs/kb/` 的笔记记录了 API 面、ABI 版本、硬件开关规则与已知平台缺口。EXT 扩展这一轮编译通过 11/11 个 Lazarus 工程（Release）与 5/5 个 Delphi 工程；组件清单见 `EXT/README.md`，演示说明见 `EXT/demo/README.md`。

---

## 许可与第三方声明

本仓库的 Pascal 绑定、媒体单元与文档由老张（PassByYou888）编写，以 **GNU Lesser General Public License v2.1 或更新版本**（LGPL-2.1-or-later）发布，与 FFmpeg 的库许可模式一致。见根目录 `LICENSE`。

可选的 `EXT/` 扩展目录是独立的 **GPL-3.0-or-later** 子项目（`EXT/LICENSE`、`EXT/THIRD_PARTY_NOTICES.md`、`EXT/LICENSES/`）。其 `EXT/lib` 依赖闭包包含作者的 Z 核心/光栅/绘图栈、Z-H264 项目（GPL-3.0-or-later，含 Fev H.264 代码）、部分源自 FFmpeg HEVC 实现的 Z-H265 单元（LGPL-2.1-or-later，发布在 Z-H265）、MiniAudio Pascal 移植（原为 MIT），以及第三方组件（AGG/AggPasMod、pascal_jls、源自 CharLS 的算术编码、JsonDataObjects、mbed TLS Blowfish、IJG JPEG、源自 libwebp 的代码、FastMD5/MD5_Transform-x64）。这些条款与 GPLv3 兼容。根绑定的许可仍为 LGPL-2.1-or-later，不再换许可；同时包含两部分的再分发组合作品落入 GPL-3.0-or-later。

本仓库绑定 **FFmpeg 9.0.2**（Copyright (c) the FFmpeg developers），FFmpeg 本身依其构建配置以 LGPL/GPL 分发。绑定层不改换 FFmpeg 的许可；运行时使用的 FFmpeg 库适用上游 FFmpeg 的版权与许可声明。

`prebuilt/` 下的预编译二进制包是**GPL v3** 分发版，以 `--enable-gpl` 构建并静态链接 libx264；官方 win64 full build 还包含 libx265。每个包保留其上游构建随附的许可文件（见 `prebuilt/LICENSE.txt`）。**libx264** 为 GPL-2.0-or-later（或可向其作者购买商业许可）；**libx265** 为 GPL-2.0（或可向其作者购买商业许可）。由于 x265 是 GPL-2.0 而预编译包标注 GPLv3，再分发这些二进制前请核实 x265 的 GPLv2 兼容性与上游包条款。预编译包还可能带有其他组件，其声明列在包内许可文件中。

本仓库不打包任何 FFmpeg 源码树。作者不授予专利许可；H.264/AVC、H.265/HEVC、AAC 及其他编解码标准可能依司法辖区与用途需要单独的专利池或权利人许可。本节不构成法律意见。

---

## 依赖

- 本仓库是独立项目，不声明对其他仓库的强制依赖：FFmpeg 绑定只需要 Pascal RTL，可选的 `EXT/` 演示基于 `EXT/lib` 随仓的依赖闭包构建（该闭包的同源仓库是 Z 家族仓库，如 Z-H264、Z-H265 与 Z-MediaKit）。工具链、第三方组件与运行时要求见上文各节。

---

## 技术体系

按源码文件归类：

- FFmpeg 与媒体播放（S15）
- H.264 视频编解码（S13）
- H.265 / HEVC 视频编解码（S14）
- 音频设备与编解码支持（S16）
- 渲染与图形（S09）
- 核心库（S01）

---

## 代码量统计

- 代码行（非空、非注释）：318,021
- 物理行：408,159
- 代码文件：449
- 语言分布：Pascal 318,021（100.0%）
- 统计规则：代码行为非空、非注释行；不含二进制与窗体/工程描述文件。统计覆盖 24 个绑定源文件、EXT 库闭包（计入 370 个 `.pas`/`.inc` 文件；其 11 个 `.obj` 目标文件与 2 个 `.res` 字体为二进制）以及 16 个演示工程（计入 55 个源文件）。

---

## AI 重生成成本假设估算

> 说明：本仓库不一定完全由 AI 编写，很多代码可能是人工编写的。下面的数字只是用 AI 从零重生成整个代码库的假设性预算，不是实际支出。基于 2026 年 12 月的 API 标价（1 美元 ≈ 7.1 元人民币），假设白天工作（不用 DeepSeek 空闲时段折扣），并依据统计估算每个项目平均失败 3 次以上；这里保守假设失败 3 次（1 次成功 + 3 次失败重试 = 共 4 次尝试），每次尝试输入按源 token 的 5 倍、输出按 2 倍计算，不含缓存与 Batch 折扣。
>
> 没有项目是凭空变出来的：每个项目都经过反复失败、挫折与重试，这正是 AI 智能体开发软件的常态。在智能体与 AI 时代成为主流之前，作者也经常推翻自己的设计与架构；每一次推翻都是向前一步，每一次推翻都意味着从零重来。这种演进的痕迹可以在 ZServer4D 等项目中，以及从 ZNet 到 ZNetV2 的路径上看到。

- 源码规模：约 3,912,010 tokens（按 3.34 字符/token 估算）
- 估算 token 消耗：输入约 78,240,200 tokens，输出约 31,296,080 tokens
- DeepSeek（deepseek-v4-pro 白天价）：约 1,549 元人民币（218 美元）
- Claude（Claude Sonnet 5.5/5.6）：约 3,329 元人民币（469 美元）
- GPT（GPT-6.2 Sol）：约 3,329 元人民币（469 美元）

---

## 演示截图

11 个 Lazarus 演示的代表性截图（q50 JPEG，存放在 `EXT/demo/screenshots/`；在收集归档前从演示运行中捕获）。

`_176_ffmpeg_miniaudio_VideoPlayer` —— Player3 + MiniAudio 视频播放，带 WASAPI 音频时钟：

![_176_ffmpeg_miniaudio_VideoPlayer](EXT/demo/screenshots/_176_ffmpeg_miniaudio_VideoPlayer.jpg)

`_177_ffmpeg_miniaudio_LiveStream` —— Player3 + MiniAudio 直播流播放器，带重连：

![_177_ffmpeg_miniaudio_LiveStream](EXT/demo/screenshots/_177_ffmpeg_miniaudio_LiveStream.jpg)

`_178_ffmpeg_miniaudio_MoviePlayer` —— Player3 + MiniAudio 电影播放器，带音频主时钟：

![_178_ffmpeg_miniaudio_MoviePlayer](EXT/demo/screenshots/_178_ffmpeg_miniaudio_MoviePlayer.jpg)

`_900_FFmpegVsPascalCodec` —— 在 60 帧相同画面上六路对比 libx264/libx265 与 Z.H264/Z.H265：

![_900_FFmpegVsPascalCodec](EXT/demo/screenshots/_900_FFmpegVsPascalCodec.jpg)

`_901_VclRenderEncodeLab` —— 五路渲染 → 编码 → 解码对比，带字节数与 PSNR 打分：

![_901_VclRenderEncodeLab](EXT/demo/screenshots/_901_VclRenderEncodeLab.jpg)

`_902_DecodePlaybackLab` —— 解码帧回放，带分屏、闪烁、差分与 PSNR 视图：

![_902_DecodePlaybackLab](EXT/demo/screenshots/_902_DecodePlaybackLab.jpg)

`_903_SeekIndexLab` —— 关键帧索引随机访问认证（300 次 seek 全部落在目标帧）：

![_903_SeekIndexLab](EXT/demo/screenshots/_903_SeekIndexLab.jpg)

`_904_SeekDirectLab` —— 由自适应单页渲染的直接 seek 认证：

![_904_SeekDirectLab](EXT/demo/screenshots/_904_SeekDirectLab.jpg)

`_905_LivePushLab` —— 把生成的 H.264 测试画面做 RTMP 直播推流：

![_905_LivePushLab](EXT/demo/screenshots/_905_LivePushLab.jpg)

`_906_LivePullLab` —— RTMP 直播拉流，实测 fps、解码耗时与重连次数：

![_906_LivePullLab](EXT/demo/screenshots/_906_LivePullLab.jpg)

`_907_LivePullGL` —— 拉到的直播流由 Z 绘图引擎作为 OpenGL 纹理呈现：

![_907_LivePullGL](EXT/demo/screenshots/_907_LivePullGL.jpg)

---

## 许可与法律风险自查清单

> 本清单是工程自查，不是法律意见，也不保证权属无瑕疵；使用或分发前请阅读根目录 `LICENSE`、`THIRD_PARTY_NOTICES.md` 与 `LICENSES/`。

- **根许可**：LGPL-2.1（见根目录 `LICENSE`）；动态链接与静态链接义务不同，第三方组件保留各自的许可。
- **源码再分发**：保留根 `LICENSE`、版权声明、源文件文件头与第三方许可声明；修改第三方文件时保留原始声明并说明改动。
- **二进制与模型分发**：随包附带本仓库许可与第三方声明；如果 Release 资产含第三方库或模型，按上游要求附上完整许可文本与署名。
- **商业 / 闭源分发**：只要满足链接、源码可得性与可替换性义务，LGPL 允许与专有程序组合；静态链接或修改库本身之前请核查每一项义务。
- **专利与标准**：涉及编解码器、算法、模型或行业标准时，本仓库许可不授予专利许可；商业分发前请自行做 FTO / 专利评估。
- **不提供担保**：软件按“原样”提供，不担保适销性、特定用途适用性或非侵权；使用风险自负。
- **结论**：如果无法接受上述任何残余风险，请替换相关组件、取得许可，或停止使用或分发本项目。

## 关于作者

**老张（QQ：600585）** —— 独立开发者（PassByYou888），长期维护 Z 系开源项目。项目与反馈：<https://github.com/PassByYou888>。
