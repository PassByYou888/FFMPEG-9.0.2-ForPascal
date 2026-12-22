# FFMPEG-9.0.2-ForPascal 许可协议统一说明

> 适用项目：`FFMPEG-9.0.2-ForPascal`（GitHub：`PassByYou888/FFMPEG-9.0.2-ForPascal`）
> 规范版本：Z 系 GitHub 开源项目《许可协议统一规范》v1.0（2026-12-21）
> 整理基线：`main` 分支提交 `21cbb1f`（整理前 HEAD）；2026-12-23 增补 `EXT/` 扩展目录（GPL-3.0-or-later 子项目）口径；本文件只汇总许可事实，不替代根 `LICENSE` 与第三方许可原文，也不构成法律意见。

## 1. 结论速览

- 项目定位：Object Pascal 绑定库 + 多平台预编译 FFmpeg 9.0.2 共享库
- 根许可：**LGPL-2.1-or-later（Pascal 绑定层与文档）**
- SPDX 标识：`LGPL-2.1-or-later`
- 版权归属：Copyright (c) 2026 老张（PassByYou888）；FFmpeg 部分 Copyright (c) the FFmpeg developers
- 根许可全文：`LICENSE`（LGPL-2.1-or-later）；预编译二进制包另附 `prebuilt/LICENSE.txt`（GPLv3）
- 第三方材料登记：根绑定层无独立第三方声明目录，其第三方与预编译包许可见 README 与 `prebuilt/LICENSE.txt`；`EXT/` 扩展目录自带 `EXT/LICENSE`（GPL-3.0-or-later）、`EXT/THIRD_PARTY_NOTICES.md` 与 `EXT/LICENSES/`
- 许可结构：绑定层 LGPL-2.1-or-later；`EXT/` 为独立 GPL-3.0-or-later 子项目（组合分发时整合作品按 GPL-3.0-or-later，绑定层单独使用仍为 LGPL-2.1-or-later）；释放的预编译二进制包为独立的 GPLv3 分发物
- 商业分发关注度：**中**。绑定层与预编译包适用不同许可；再分发预编译包须按 GPLv3，并先核对 x265（GPL-2.0）与整包 GPLv3 声明的兼容性。

## 2. 原创部分与许可范围

本仓库的 Pascal 绑定、媒体单元与文档由老张编写，按根目录 `LICENSE` 的 LGPL-2.1-or-later 发布；绑定层不改变 FFmpeg 上游及其预编译包内各组件的原许可。

`EXT/` 扩展目录（`EXT/lib` 依赖闭包、16 个 Lazarus/Delphi 演示工程与截图）由老张（PassByYou888）及所列同作者/第三方项目构成，按 `EXT/LICENSE` 的 GPL-3.0-or-later 发布，不重新许可根绑定单元。

## 3. 第三方组件与派生来源

- FFmpeg 9.0.2：Copyright (c) the FFmpeg developers，上游按构建配置适用 LGPL 或 GPL；本仓库只做动态绑定与 ABI 转录，不重新许可 FFmpeg。
- 预编译包 `win64.7z`：官方 gyan.dev `full_build-shared` 9.0.2，GPLv3，包含 libx264、libx265 及其他外部编解码器；其余九个目标为 zig cc 交叉构建、静态链接 libx264，标注 GPL。
- libx264：GPL-2.0-or-later 或商业许可；libx265：GPL-2.0 或商业许可；预编译包还可能包含其他组件，其声明见各包内许可文件。
- `EXT/lib` 依赖闭包：Z 基础库/光栅/绘制层（作者原创，GPL-3.0-or-later）；Z.H264（Z-H264 项目，GPL-3.0-or-later，含 Fev H.264 代码）；Z.H265（FFmpeg HEVC 派生，LGPL-2.1-or-later，经 Z-H265 项目发布）；MiniAudio Pascal 移植（上游 Unlicense/MIT-0，移植版原 MIT）；AGG/AggPasMod（AGG 2.4）、pascal_jls（MIT）、CharLS 派生算术（BSD-3-Clause）、JsonDataObjects（MIT）、mbed TLS Blowfish（Apache-2.0）、IJG JPEG、libwebp 派生（BSD-3-Clause）、FastMD5/MD5_Transform-x64（LGPL-3.0-or-later 使用）。逐文件归属见 `EXT/THIRD_PARTY_NOTICES.md`，许可全文见 `EXT/LICENSES/`。Z.AES 为独立编写（clean-room）实现并为 Delphi 兼容做了类型调整；Z.Int128 来源待核实，属残余风险。
- 仓库根许可为 LGPL-2.1-or-later，不覆盖预编译包中的 GPL 组件，也不覆盖 `EXT/` 的 GPL-3.0-or-later 部分；上游 FFmpeg 版权与许可提示适用于运行时使用的 FFmpeg 库。

## 4. 非代码资产、预编译产物与外部依赖

- 十个平台的 `.7z` 预编译动态库作为 GitHub Release 附件发布，不存入 Git 历史；每个包保留上游构建随附的许可文件。
- `prebuilt/SHA256SUMS.txt` 提供校验值；使用前应核对包来源与完整性。

## 5. 专利、标准与名称

- H.264/AVC、H.265/HEVC、AAC 等标准涉及独立专利许可体系；LGPL/GPL 只涉及著作权，不授予专利许可。
- 硬件加速、流推送与播放器单元提到的 FFmpeg 能力受上游构建开关与目标系统驱动影响，与本仓库许可无关。

## 6. 分发义务与使用前自评

- 分发源码或二进制前：保留 `LICENSE`、版权声明与源文件头归属；根绑定层的第三方与预编译包声明见 README 与 `prebuilt/LICENSE.txt`，`EXT/` 的第三方声明与许可全文见 `EXT/THIRD_PARTY_NOTICES.md` 与 `EXT/LICENSES/`。分发 `EXT/` 及其组合作品时须按 GPL-3.0-or-later 履行 GPLv3 源码提供义务。
- 修改第三方文件时：保留原版权头与许可声明，并注明修改内容与日期。
- 商业分发、闭源集成、应用商店或硬件内置前：逐项核对第 3、4、5 节的第三方条款与专利状态；GPL 项目不得把衍生作品改为闭源专有许可。
- 不接受任一残余风险时：先替换相关组件或取得授权，否则不要使用或分发。

## 7. 残余风险与待办

- 预编译包 `win64.7z` 含 libx265（GPL-2.0）而整包标注 GPLv3；向第三方再分发二进制前应核对 GPLv2 与 GPLv3 的兼容性及上游包条款。
- 根绑定层没有独立的第三方清单与许可全文目录（只在 README 与包内文件说明，`EXT/` 的合规材料不覆盖预编译包）；正式分发预编译二进制前应按目标包补齐 FFmpeg、x264、x265 及其他组件的许可文本。
- `EXT/lib` 的残余风险：内置位图字体资源（`MemoryRaster_DefaultFont.RES` / `MemoryRaster_LargeFont.RES`）原始字体许可未记录；`Z.Cipher.imp_TSerpent.inc` 注释提到 Serpent 参考实现无单独许可声明；`Z.Int128.pas` 来源（eStreamSoftware/delphi-int128，上游无 LICENSE 文件）待核实或替换。
- LGPL 绑定层被静态编译进闭源程序时需评估 LGPL 的链接与源码提供义务。

## 8. 维护规则

- 根 `LICENSE` 是根许可的唯一权威文本；本文件只做汇总，冲突时以根许可与第三方原文为准。
- 新增或升级第三方代码、资源、预编译产物时，同步更新 `THIRD_PARTY_NOTICES.md`、`LICENSES/`、源文件头与本文件。
- 第三方许可不得被根许可覆盖或重写；不得删除上游版权头与许可文本。
- 修改本文件须更新整理日期与基线提交。

## 9. 声明

本文件不构成法律意见，不提供专利 FTO 分析，也不构成权利无瑕疵担保。采用前请按自身使用场景核对全部许可原文；有商业或合规疑问时咨询专业律师。
