# MiniAudioPortPascal

> **Z 系开源项目导航**：本项目属于 Z 系开源生态。项目入口 [zpascal.net/capability/miniaudio.html](https://zpascal.net/capability/miniaudio.html) · 能力与下载总览 [zpascal.net](https://zpascal.net/) · 桌面工作台 [Z-Studio](https://zpascal.net/zstudio.html) · 开源主页 [GitHub @PassByYou888](https://github.com/PassByYou888) · 问题反馈 [Issues](https://github.com/PassByYou888/MiniAudioPortPascal/issues)

> 中文版：[README.md](README.md) | English version: [README_en.md](README_en.md)

﻿# MiniAudioPortPascal

> **开发理念：以人类为中心，借助 AI 的力量。** 老张的所有项目都坚持这一原则：离开 AI 之后，人类仍然可以胜任并接手现有的开发。例如，你现在使用一个仓库的代码继续开发，可以完全脱离 AI，依靠源码、文档和常规工程流程独立完成；AI 只是加速开发的力量，不是接手项目的门槛。

**MiniAudioPortPascal：把 GitHub 上广受欢迎的 C 语言单文件音频库 miniaudio 完整移植到 Pascal 的重量级开源工程——一次从设备后端、DSP 到引擎层的纯 Pascal 重写。统一使用 `MA.*` 命名空间，内置原生 Pascal 的 MP3 / AAC / FLAC / Opus 编解码库、播放与采集、混音与空间音效，以及 31 个 Delphi / Lazarus 演示工程；MIT。**

> **作者的话**：C 社区的 miniaudio 以“单个头文件、无外部依赖、全平台”闻名，是很多项目首选的音频底座。把这样一套约 8.3 万行的音频库真正搬到 Pascal，不是简单包一层 C DLL，而是把设备、DSP、引擎、节点图、编解码桥接一层层重写成 Delphi / FPC 都能编译、能调试、能直接改进的纯 Pascal 代码。这个仓库还把 Z 系里成熟的 MP3 / AAC / FLAC / Opus 编解码库和它们真正依赖的基础框架完整带出来，只把命名空间统一改成 `MA.*`。MIT 开源，欢迎直接拿去用、改、集成。

---

## 你现在在哪

第一次打开这个仓库，可以按下面的顺序往下看：

1. **[这个仓库有什么用](#这个仓库有什么用)** — 三分钟了解它包含什么、能做什么、适合谁。
2. **[一次重量级的跨语言移植](#一次重量级的跨语言移植把广受欢迎的-c-版-miniaudio-带进-pascal)** — 看这次重量级移植如何把 C 版 miniaudio 带进 Pascal。
3. **[应用级音频编解码统一出口](#应用级音频编解码统一出口拿起来就能用)** — 为什么说它是拿来就能用的应用级音频框架。
4. **[仓库结构与使用](#仓库结构与使用)** — 看目录、最小接入方式和 pmmake 构建命令。
5. **[项目状态与边界](#项目状态与边界)** — 看本轮实测结果、兼容范围和没有验证的部分。
6. **[全部 Demo 界面截图](#全部-demo-界面截图)** — 31 张真实界面截图全部放在本文末尾，读完正文可以直接滑到最后看图。

想单独看 demo 清单和构建方法，去 [demos/README.md](demos/README.md)；想读母体技术笔记，去 [docs/README.md](docs/README.md)；想让 AI 代理快速建立索引，把 [llms.txt](llms.txt) 交给它。

---

## 这个仓库有什么用

- **一站式 Pascal 音频栈**：在 `MA.MiniAudio.*` 的 MiniAudio Pascal API 之上，完整带入 `MA.MP3.*`、`MA.AAC.*`、`MA.FLAC.*`、`MA.Opus.*` 四个原生 Pascal 编解码库，以及 `MA.Sound` / `MA.Sound.MiniAudio` 高层声音适配层，可用于播放、采集、解码、编码、混音、空间音效和离线 PCM 渲染。
- **保留 Z 体系强依赖风格**：基础框架源码随仓库一起发布，包括 `MA.Core`、`MA.Define.inc`、ZDB / ObjectData / MediaCenter 等支撑单元；不剥离、不改写依赖架构，只把原来的 `Z.*` 单元与 include 前缀统一重命名为 `MA.*`，结构与原 Z 体系保持同构，便于对照和移植。
- **完整可编译的源码集**：`src/` 共 197 个文件 = 134 个 `.pas` + 59 个 `.inc` + 3 个 `.obj` + 1 个 `.s`。193 个 `Z.*` 源码 / include 已全部映射为 `MA.*`；`Z.MD5_32.obj`、`Z.MD5_64.obj` 与 `mp3_sse2_win64.obj` / `.s` 按链接原名保留。
- **Windows 系统声音环回采集（WASAPI loopback）**：WASAPI 后端支持 `ma_device_type_loopback`，使用默认渲染端点加 `AUDCLNT_STREAMFLAGS_LOOPBACK` 实时采集系统正在播放的声音；系统静音或无声时仍向采集时钟补零样本，保证录屏 / 录屏视频的音画同步不缩短、不漂移。
- **双编译器演示与真实截图**：31 个界面 demo（20 个 Lazarus/FPC + 11 个 Delphi）覆盖 MiniAudio、MP3、AAC、FLAC、Opus，统一由 `pmmake` 生成 / 重构工程；仓库附带每个 demo 对应的 31 张界面截图，全部在 `demos/screenshots/`，并统一展示在本文末尾。
- **方便二次开发和 AI 接手**：原始母体的详细技术笔记收录在 `docs/`，`llms.txt` 提供面向大语言模型和自动化代理的仓库索引；`src/` 内部的单元前缀、include 和 demo 引用均已统一为 `MA.*`。

### 一次重量级的跨语言移植：把广受欢迎的 C 版 miniaudio 带进 Pascal

[miniaudio](https://github.com/mackron/miniaudio) 是 C 社区广受欢迎的音频库：截至 2026 年末，上游在 GitHub 已获得约 **7.8k Star、671 Fork**，以单个 `miniaudio.h` 提供播放、采集、解码、编码、DSP、混音、效果、3D 空间化和跨平台音频后端。**MiniAudioPortPascal 不是给它包一层 C DLL，而是把它的公开 API 和核心子系统用纯 Pascal 重写 / 移植过来**，让 Delphi、Lazarus 和 FPC 工程可以直接编译、调试、裁剪和二次开发。

这是一次分量很重的工程：上游 0.11.26 是一个约 **8.3 万行**的单头文件，暴露约 **1,187 个 `MA_API` 入口**；仓库中的核心移植层由 **35 个 `MA.MiniAudio.*.pas` 单元、约 22,675 行纯 Pascal** 组成，覆盖类型与结果码、数据转换、重采样、通道映射、环形 / 分页缓冲、数据源、节点图、滤波器、增益与淡入淡出、空间化、引擎混音、资源管理、异步任务、VFS，以及 **WASAPI / WinMM / ALSA / CoreAudio / AAudio / Null 六套音频后端**。这不是薄封装，而是把一整套成熟音频架构真正落到了 Pascal 里。

### 应用级音频编解码统一出口：拿起来就能用

很多音频库只解决一个点：要么只提供设备回调，要么只做某一种编码格式。**MiniAudioPortPascal 的定位是应用级音频编解码的统一出口**：面对 WAV、MP3、AAC、FLAC、Opus，你不需要分别研究四套编解码库，不需要自己拼采样率转换、通道映射、缓存和混音；直接用 `MA.MiniAudio.*` 的 `TmaDecoder`、`TmaEncoder`、`TmaEngine`、`TmaSound`、`TmaResourceManager` 就能完成解码、编码、播放、采集、混音、特效和空间化。

对应用开发者来说，接入负担很低：

- **源码自足、随工程编译**：全部核心源码随仓库提供，不需要再去拼装第三方音频 SDK，也不用处理外部 DLL 版本和运行库缺失。
- **统一高层入口**：`TmaDecoder` 按内容自动识别 WAV / FLAC / Opus / AAC / MP3，`TmaEncoder` 支持 WAV / FLAC / AAC / MP3 / Opus；常用场景直接调用高层即可，需要精细控制时也能下沉到低层 API。
- **复杂能力内置**：缓存与异步加载、重采样、采样格式转换、声道混合、节点图、滤波器、混响、延迟、空间化都已在库内完成。
- **稳定可靠、便于排错**：`MA_*` 结果码与上游 0.11.26 数值一致，并提供错误描述；对象封装遵循 Pascal 工程习惯，Delphi 与 FPC 双编译器均可使用。

把复杂留在库里，把简单稳定留给调用方——**这是一个面向真实应用的音频框架，拿来就能用，没有任何额外负担**。

### 适用场景

- 需要在 Delphi 13 或 FPC 3.2.2 / Lazarus 4.8 工程里使用完整纯 Pascal 音频播放、采集、编解码、混音与空间音效引擎的桌面工具、命令行程序或服务端组件。
- 希望保留 Z 系基础库能力（流、容器、对象存储、日志等），但使用独立命名空间 `MA.*` 与原 Z 库并存或逐步迁移的移植项目。
- 需要参考、裁剪或验证 MiniAudio API、Windows / Linux / macOS / Android 音频后端桥接层（WASAPI / WinMM / ALSA / CoreAudio / AAudio / Null）以及 MP3 / AAC / FLAC / Opus 编解码桥接的工程。
- 作为学习纯 Pascal 音频引擎结构、统一命名空间改写和 pmmake 多工程构建的参考仓库。

如果你只需要单一编解码能力且不想引入基础框架，可以选择对应的独立组件仓库（[Z-MP3](https://github.com/PassByYou888/Z-MP3)、[Z-AAC](https://github.com/PassByYou888/Z-AAC)、[Z-Flac](https://github.com/PassByYou888/Z-Flac)、[Z-Opus](https://github.com/PassByYou888/Z-Opus)）；如果需要视频编解码、容器和媒体管线，应选择更大的媒体体系（如 Z-MediaKit）或 FFmpeg。本仓库的定位是**完整保留 Z 体系依赖、开箱即用的 MiniAudio 应用级音频栈**，不是零依赖小库；但所有依赖源码都随仓库提供，不需要外部二进制 SDK。

### 界面截图

31 张真实 demo 界面截图已经统一放在本文末尾的 [全部 Demo 界面截图](#全部-demo-界面截图)。正文只保留说明，不影响阅读；看完功能后直接滑到文末，就能看到每一项能力对应的实际界面。

---

## 独立组件说明

MiniAudioPortPascal 最初来自 Z 系中的 `Z.MiniAudio.*`、`Z.Sound.MiniAudio` 以及母体的 MiniAudio Pascal 移植，同时依赖 Z 体系的 `Z.Core`、`Z.Define.inc`、ZDB / ObjectData / MediaCenter 和 MP3 / AAC / FLAC / Opus 编解码组件。它不是简单地“剥离 Z 系变成零依赖库”，而是把这些组件连同基础框架按原始强依赖关系完整打包，再通过 Pascal Unit Rewrite 把全部 `Z.*` 单元和 include 统一改名为 `MA.*`，使它成为一个可以独立放进 `src/` 编译、又保持 Z 系架构风格的完整音频项目。

本仓库**不是** Z 系官方上游，也不包含 Z 体系的所有模块；它包含的是 MiniAudio 音频栈所需的框架与编解码闭包。可以直接复制、修改、分发并集成，也可以作为原 Z 体系项目向 `MA.*` 命名空间迁移或并存的参考。

---

## 算法、著作权与专利说明

> 本节不是法律意见。商业使用请结合所在法域咨询专业律师。

- **著作权与许可**：本仓库的原有封装、整合、演示采集与文档按根目录 [`LICENSE`](LICENSE) 中的 MIT 许可证发布（Copyright (c) 2026 老张）；再分发时需保留版权声明与许可声明。MiniAudio 部分是对 [mackron/miniaudio](https://github.com/mackron/miniaudio) 0.11.26 公开 API 的 Pascal 移植，上游 miniaudio 为 Unlicense / MIT-0 双许可，Pascal 移植与注释由作者编写；上游使用的 stb_vorbis、dr_wav 等子模块仍按其各自上游许可保留声明。各编解码库的来源与实现说明见 `docs/miniaudio.md`、`docs/mp3.md`、`docs/aac.md`、`docs/flac.md`、`docs/opus.md`。
- **随仓库附带的 Z 基础辅助单元**：`src/` 的闭包并非全部为作者独家原创，还包含或整理了以下第三方组件，原版权与许可仍归各自权利人：`MA.Delphi.JsonDataObjects.pas`（JsonDataObjects，MIT，Copyright (c) 2015-2016 Andreas Hausladen）；`MA.MD5.pas` 及汇编（Peter Sawatzki / Maxim Masiutin 的公开工作，MPL-2.0 或 LGPL-3.0-or-later 双许可）；`MA.AES.pas`（历史来源注释：EldoS / Alexander Ionov）与 `MA.Int128.pas`（历史来源注释：eStreamSoftware/delphi-int128）；`MA.Cipher.imp_TBlowfish.inc`（mbed TLS 移植，Apache-2.0，ARM Limited）；`MA.Cipher.imp_TSerpent.inc`（Serpent 官方参考实现移植，上游未附明确许可文本，列为残余风险）；`MA.Snappy_Pas.pas`（Google Snappy 算法的纯 Pascal 实现，BSD-3-Clause）。再分发时应保留这些归属与许可声明。
- **格式与实现**：仓库涉及 WAV、MP3（MPEG-1/2/2.5 Layer III 等）、AAC-LC（ADTS / M4A）、FLAC、Opus（CELT-only / Ogg Opus）、RIFF、Ogg 等公开格式；仓库不附带 ISO/IEC、IETF 等标准文本，仅包含互操作所需的实现代码与数据表。各编解码库的完整能力与子集限制以对应 `docs/*.md` 为准。
- **算法**：滤波、重采样、MDCT / IMDCT、Huffman、量化、混音、空间化等均为公开的数学与工程方法；著作权通常保护具体代码表达，不延及抽象算法、数学公式或格式思想，不同法域的具体认定不同。
- **专利**：不同格式的专利状态不同。就作者所知，Fraunhofer 的 MP3 主要相关专利已到期；AAC **不是免版税标准**，商业分发 AAC 编解码器在部分国家/地区可能需要 Via LA 等专利池许可，作者不提供任何专利许可（MIT 仅涉及代码著作权）；FLAC 与 Opus 设计为免版税开放标准，但专利具有地域性和时效性，作者无法对任何国家或地区的专利状况作保证。计划大规模商业分发、硬件嵌入或进入专利活跃市场前，请自行检索专利或咨询专业律师；详细说明见各 `docs/*.md`。
- **名称与标识**：`MiniAudioPortPascal`、`MiniAudio`、`Z`、`MA`、`MP3`、`AAC`、`FLAC`、`Opus` 等名称仅用于说明来源或格式兼容性，不代表 mackron、Xiph.Org、IETF、ISO/IEC、Fraunhofer、Dolby 或任何专利池的官方认证、赞助或背书。
- **无担保**：本项目按“现状”提供，不提供任何明示或暗示担保，使用风险由使用者自行承担，详见 [`LICENSE`](LICENSE)。

---

## 仓库结构与使用

```text
src/                             库本体（MA.* 命名空间，134 个 .pas + 59 个 .inc + 3 个 .obj + 1 个 .s）
demos/                           31 个界面 demo 与构建脚本
  pmmake.pms                     生成 / 重构全部 .lpi 与 .dproj 并构建
  README.md / README_en.md       demo 清单与构建说明
  screenshots/                   31 张 JPG demo 界面截图（delphi/ 与 lazarus/ 分组，质量 50）
  delphi/MiniAudio_Demo/         5 个 Delphi/VCL MiniAudio demo
  delphi/MP3_Demo/               6 个 Delphi/VCL MP3 demo
  lazarus/MiniAudio_Demo/        5 个 Lazarus/LCL MiniAudio demo
  lazarus/MP3_Demo/              6 个 Lazarus/LCL MP3 demo
  lazarus/aac_demo/              4 个 Lazarus/LCL AAC demo
  lazarus/flac_demo/             4 个 Lazarus/LCL FLAC demo
  lazarus/Opus_demo/             1 个 Lazarus/LCL Opus demo
docs/                            母体原始技术笔记与文档索引（中英）
README.md                        中文总览（本文件）
README_en.md                     英文总览
source-data/                     本次三步工具链的原始数据源（CodeBuilder 配置与 PascalUnitRewriter 任务单 / OX2）
  README.md / README_en.md        数据源说明
llms.txt                         面向 LLM / 自动化代理的结构化仓库索引
LICENSE                          MIT 许可证
```

**最小使用方式**：把 `src/` 加入工程搜索路径（Lazarus 的 `OtherUnitFiles`，或 Delphi 全局 Library path / `DCC_UnitSearchPath`），然后按需要使用 `MA.*` 单元：

```pascal
uses
  MA.Core, MA.MiniAudio, MA.MP3, MA.AAC, MA.FLAC, MA.Opus;
```

`MA.MiniAudio` 会编译整层 MiniAudio 单元；具体 API（`TmaEngine`、`TmaDevice`、`TmaDecoder`、`TmaEncoder`、`TmaResourceManager` 等）见 [`docs/miniaudio.md`](docs/miniaudio.md)、`src/` 接口注释以及各 demo。

**生成 / 构建演示工程**：

```bat
:: 只重新生成 20 个 .lpi + 11 个 .dproj
pmmake demos\pmmake.pms

:: 生成并编译全部 demo（Release；只编译，不运行）
set DCC_UnitSearchPath=<仓库路径>\src;<仓库路径>\demos\delphi\MP3_Demo
pmmake demos\pmmake.pms --build --mode=Release
```

Lazarus 的 `.lpi` 使用相对 `OtherUnitFiles` 指向 `src/`；Delphi 的 `.dproj` 按约定不写库搜索路径（`emitpaths = off`），请使用 Delphi 全局 Library path 或上面的 `DCC_UnitSearchPath` 环境变量（`demos\delphi\MP3_Demo` 是 Delphi MP3 demo 的共享辅助单元目录）。更多细节见 [`demos/README.md`](demos/README.md)。

---

## 项目状态与边界

- **本轮编译验证（2026-12-20，Windows x64）**：
  - 第 1 步：`SourceCodeBuilderTool` 从母体的 MiniAudio、AAC、MP3、FLAC、Opus 源库、顶层 Z 基础库及 Sound 适配闭包导出，共 197 个 `src/` 文件；收集 Delphi 与 FPC 两组对应 demo 到 `demos/`。
  - 第 2 步：`pmmake` 重建 31 个 demo 工程，基线编译 **31/31 通过**（20 LPI + 11 DPROJ；FPC 3.2.2 / Lazarus 4.8 与 Delphi 13 Win64）。
  - 第 3 步：`PascalRewriteModelCli` + `PRP` 将 193 个 `Z.*` 单元 / include 重命名为 `MA.*`，同步更新库与 demo 的 `unit`、`uses`、`{$I}` 引用；`PRP` 日志以 `done.` 结束。
  - 第 4 步：`pmmake` 再次重建 31 个工程，重命名后编译 **31/31 通过**。
  - 本轮按用户要求**只做编译测试，不做运行测试**；demo 的运行时行为、各平台后端和编解码数值回归不在本轮结论内。
- **截图与素材**：`demos/screenshots/` 收录来自原 Delphi demo 集和 Lazarus demo 集的 31 张已有界面截图，已用 MemoryRaster 光栅库自行编译的转换器转为质量 50 的 JPG，并删除原 PNG；全部按分组带逐张说明直接显示在根 `README.md` / `README_en.md` 末尾；`demos/**/Binary/` 只保留音频素材，不包含 `.exe`、`.log` 等编译或运行产物。截图界面文字保留原 demo 的 `Z.*` 标题与提示文本，与当前 `MA.*` 单元命名空间的对应关系见文档说明。
- **可复现数据源**：本次实际使用的 CodeBuilder 导出配置保存在 [`source-data/codebuilder/MiniAudioPortPascal.code_cfg`](source-data/codebuilder/MiniAudioPortPascal.code_cfg)，PascalUnitRewriter 的任务单、工作区模型和 PRP 执行模型保存在 [`source-data/pascal-unit-rewriter/`](source-data/pascal-unit-rewriter/)，说明见 [`source-data/README.md`](source-data/README.md)。
- **Demo 源码兼容修正**：Delphi MP3 的 5 个窗体仍调用旧 API 名（`MP3ProbeWavSize` / `MP3ReadWav` / `MP3ProbeMp3`），已与当前 `MA.MP3` 和 FPC 图形 Demo 对齐，改为带 `File` 后缀的 `MP3ProbeWavSizeFile` / `MP3ReadWavFile` / `MP3ProbeMp3File`。
- **跨平台与依赖边界**：Windows 后端（WASAPI / WinMM）以及 FPC / Delphi Win64 编译链已验证；其他平台后端源码随库提供，但需要自行按 `docs/miniaudio-platforms.md` 配置并验证。部分高层单元（如 `MA.Sound` / `MA.Sound.MiniAudio`）依赖随仓库提供的 ZDB / MediaCenter / ObjectData 支撑单元。
- **未承诺项**：不承诺产品级 SLA 或长期兼容性；没有在 macOS、Linux、Android 或移动端完成运行验证。`docs/` 中的技术笔记保留母体原始 `Z.*` 和旧目录写法，阅读时可按 `Z.` → `MA.` 对应到本仓库单元。

---

## 许可证

**MIT**，见根目录 [`LICENSE`](LICENSE)。可自由使用、复制、修改、合并、发布、分发、再许可和销售；再分发时保留版权声明与许可声明即可。专利许可不在 MIT 范围内。

---

## 相关项目：Z 系音视频技术体系

Z 系音视频技术体系由**音视频应用框架**、**基础视频支持库**和**基础音频支持库**组成。各仓库之间**没有强制代码依赖**，都能单独复制使用；但在技术体系上它们同属一个整体，由上层应用框架把编解码库集结成一套完整的纯 Pascal 媒体栈。

- **音视频应用框架（上层，集结编解码库）**
  - **[Z-MediaKit](https://github.com/PassByYou888/Z-MediaKit)** —— 纯 Pascal 音视频容器、播放与流媒体框架：原生完成 MP4 / MKV / FLAC 的封装与解封装，调度 H.264 / H.265 视频编解码与 MP3 / AAC / FLAC / Opus 音频编解码（在 `dep/` 中以 `Z.*` 原名随库提供），支持 RTSP / RTMP 推流拉流和以音频为主时钟的原生播放器。
  - **[MiniAudioPortPascal](https://github.com/PassByYou888/MiniAudioPortPascal)** —— 应用级 Pascal 音频框架：把 MP3 / AAC / FLAC / Opus 四个基础音频编解码库（以 `MA.MP3.*` / `MA.AAC.*` / `MA.FLAC.*` / `MA.Opus.*` 形态）连同 MiniAudio 引擎、播放与采集、混音和空间音效集结为一套统一的 `MA.*` 音频栈。
- **基础视频支持库（视频编解码，独立仓库）**
  - **[Z-H264](https://github.com/PassByYou888/Z-H264)** —— 纯 Pascal H.264 Baseline 编解码库：Annex-B 裸流读写门面、片级并行多线程编码、多线程解码、Win64 x64 SIMD，GPL-3.0-or-later。
  - **[Z-H265](https://github.com/PassByYou888/Z-H265)** —— 纯 Pascal H.265/HEVC 帧内 IRAP 编解码库：Annex-B 裸流读写门面、16x16 CTB 帧内编码与解码、片级并行多线程和帧级批解码、Win64 x64 SIMD，GPL-3.0-or-later。
  - **[Z-GIF](https://gitee.com/passbyyou888/Z-GIF)** —— 纯 Pascal GIF87a/GIF89a 编解码库：完整 LZW、精确/中位切分 256 色量化、Floyd-Steinberg 抖动、透明、隔行、delta 动画优化、逐帧合成、TMRaster 门面，GPL-3.0-or-later。
- **基础音频支持库（音频编解码，四个库互不依赖）**
  - **[Z-MP3](https://github.com/PassByYou888/Z-MP3)** —— 独立的纯 Pascal MP3 编解码库（MPEG-1 Layer III 编码器 + 解码器，支持 WAV / ID3 / Xing-LAME）。
  - **[Z-AAC](https://github.com/PassByYou888/Z-AAC)** —— 独立的纯 Pascal AAC-LC 编解码库（支持 ADTS / M4A / WAV 读写）。
  - **[Z-Flac](https://github.com/PassByYou888/Z-Flac)** —— 独立的纯 Pascal 原生 FLAC 编解码库。
  - **[Z-Opus](https://github.com/PassByYou888/Z-Opus)** —— 独立的纯 Pascal Opus（CELT-only）与 Ogg Opus 编解码库。
- **构建工具**：**[Z-PasMake / pmmake](https://github.com/PassByYou888/Z-PasMake)** —— 上述仓库的演示工程统一由 pmmake 生成与构建。

**本仓库在体系中的位置**：本仓库（MiniAudioPortPascal）是音频方向的**应用框架**，把 MP3 / AAC / FLAC / Opus 四个**基础音频支持库**（在这里以 `MA.MP3.*` / `MA.AAC.*` / `MA.FLAC.*` / `MA.Opus.*` 形态随仓库提供）连同 MiniAudio 引擎、播放与采集、混音和空间音效全部集结在一起。向视频方向，[Z-MediaKit](https://github.com/PassByYou888/Z-MediaKit) 的播放器使用仓库内自带的 MiniAudio 播放子集，并把视频编解码库 [Z-H264](https://github.com/PassByYou888/Z-H264)、[Z-H265](https://github.com/PassByYou888/Z-H265) 与四种音频编解码、MP4 / MKV / FLAC 容器和 RTSP / RTMP 流媒体组成完整的音视频体系。

---

## 技术体系构成

按项目源码文件归类：

- 音频编解码与语音体系（S16）
- 基础库体系（S01）

---

## 代码量统计

- 代码行（非空、非注释）：196,772 行
- 物理行：245,325 行
- 代码文件：263 个
- 语言构成：Pascal 196,491 行（99.9%）；ASM 281 行（0.1%）
- 统计口径：代码行为非空且非注释行，不统计二进制、窗体与工程描述文件。

---

## AI 重生成成本假设估算

> 说明：本仓库代码不一定是全部由 AI 生成，很多可能由人工编写；以下仅为“如果本项目全部代码由 AI 从零重新生成”的假设性估算，不代表实际发生费用。价格按 2026 年 12 月 API 标价（1 美元 ≈ 7.1 元人民币）；假设白天工作（不使用 DeepSeek 夜间空闲折扣），按统计学估算，平均每个项目会失败 3 次以上；这里按 3 次失败保守计算（1 次成功 + 3 次失败重试，共 4 次尝试），每轮尝试按源码 token 的输入 5 倍、输出 2 倍计算，不含缓存与 Batch 折扣。
>
> 所有项目都不是凭空造出来的，而是在反反复复的失败、跌倒与重试中不断尝试做出来的，这也是 AI 智能体开发项目的常态。在智能体与 AI 时代普及之前，作者经常推翻自己的设计与架构；每一次推翻都是一次进步，每一次推翻也都是从头再来。大家可以从 ZServer4D，以及从 ZNet 到 ZNetV2 等项目的演进中看到这种蛛丝马迹。

- 源码规模：约 2,410,741 tokens（按 3.34 字符/token 抽样换算）
- 假设 token 消耗：输入约 48,214,820 tokens、输出约 19,285,928 tokens
- DeepSeek（deepseek-v4-pro 白天价）：约 ¥955（$134）
- Claude（Claude Sonnet 5.5/5.6）：约 ¥2,054（$289）
- GPT（GPT-6.2 Sol）：约 ¥2,054（$289）

---

## 全部 Demo 界面截图

下面 31 张截图对应全部 31 个 Delphi / Lazarus 演示工程，覆盖 MiniAudio、MP3、AAC、FLAC、Opus 五个方向。截图均以 JPG（质量 50）保存并直接显示在首页；截图中的 `Z.*` 是迁移前的单元名，与当前 `MA.*` 命名空间一一对应。

### Delphi · MiniAudio_Demo（5 个）

**_950_MiniAudioDemoCenter — MiniAudio 演示导航中心：MiniAudio 四节入门 Demo 的总入口，选择进入 Hello / Player / Synth / Spatial。**

![delphi _950_MiniAudioDemoCenter](demos/screenshots/delphi/MiniAudio_Demo/_950_MiniAudioDemoCenter_screen.jpg)

**_951_MiniAudioHello — Lesson 1「Hello World」：最小音频设备初始化与播放，用很少的调用发出声音。**

![delphi _951_MiniAudioHello](demos/screenshots/delphi/MiniAudio_Demo/_951_MiniAudioHello_screen.jpg)

**_952_MiniAudioPlayer — Lesson 2「Player」：用 decoder + device 播放选定的音频文件。**

![delphi _952_MiniAudioPlayer](demos/screenshots/delphi/MiniAudio_Demo/_952_MiniAudioPlayer_screen.jpg)

**_953_MiniAudioSynth — Lesson 3「Synth」：实时合成 48 kHz / 双声道 / 440 Hz 音调与波形。**

![delphi _953_MiniAudioSynth](demos/screenshots/delphi/MiniAudio_Demo/_953_MiniAudioSynth_screen.jpg)

**_954_MiniAudioSpatial — Lesson 4「Spatial」：单声源与单听者的空间音频定位和多普勒演示。**

![delphi _954_MiniAudioSpatial](demos/screenshots/delphi/MiniAudio_Demo/_954_MiniAudioSpatial_screen.jpg)

### Delphi · MP3_Demo（6 个）

**_990_MP3_HelloWorld — MP3 Hello World：最小自测，执行 MP3 编码 / 解码往返并显示结果（可选 SSE）。**

![delphi _990_MP3_HelloWorld](demos/screenshots/delphi/MP3_Demo/_990_MP3_HelloWorld_screen.jpg)

**_991_MP3_Encode — MP3 Encoder：把 WAV 编码为 MP3，可选择目标比特率。**

![delphi _991_MP3_Encode](demos/screenshots/delphi/MP3_Demo/_991_MP3_Encode_screen.jpg)

**_992_MP3_Decode — MP3 Decoder：把 MP3 解码还原为 WAV。**

![delphi _992_MP3_Decode](demos/screenshots/delphi/MP3_Demo/_992_MP3_Decode_screen.jpg)

**_993_MP3_Batch — MP3 Batch：按目录批量执行 MP3 转换。**

![delphi _993_MP3_Batch](demos/screenshots/delphi/MP3_Demo/_993_MP3_Batch_screen.jpg)

**_994_MP3_SimdLab — MP3 SIMD Lab：针对 SIMD 汇编内核做基准测试。**

![delphi _994_MP3_SimdLab](demos/screenshots/delphi/MP3_Demo/_994_MP3_SimdLab_screen.jpg)

**_995_MP3_BitrateCurve — MP3 Bitrate Curve：比较不同比特率下的文件字节量与失真曲线。**

![delphi _995_MP3_BitrateCurve](demos/screenshots/delphi/MP3_Demo/_995_MP3_BitrateCurve_screen.jpg)

### Lazarus · MiniAudio_Demo（5 个）

**_950_MiniAudioDemoCenter — MiniAudio 演示导航中心：MiniAudio 四节入门 Demo 的总入口，选择进入 Hello / Player / Synth / Spatial。**

![lazarus _950_MiniAudioDemoCenter](demos/screenshots/lazarus/MiniAudio_Demo/_950_MiniAudioDemoCenter_screen.jpg)

**_951_MiniAudioHello — Lesson 1「Hello World」：最小音频设备初始化与播放，用很少的调用发出声音。**

![lazarus _951_MiniAudioHello](demos/screenshots/lazarus/MiniAudio_Demo/_951_MiniAudioHello_screen.jpg)

**_952_MiniAudioPlayer — Lesson 2「Player」：用 decoder + device 播放选定的音频文件。**

![lazarus _952_MiniAudioPlayer](demos/screenshots/lazarus/MiniAudio_Demo/_952_MiniAudioPlayer_screen.jpg)

**_953_MiniAudioSynth — Lesson 3「Synth」：实时合成 48 kHz / 双声道 / 440 Hz 音调与波形。**

![lazarus _953_MiniAudioSynth](demos/screenshots/lazarus/MiniAudio_Demo/_953_MiniAudioSynth_screen.jpg)

**_954_MiniAudioSpatial — Lesson 4「Spatial」：单声源与单听者的空间音频定位和多普勒演示。**

![lazarus _954_MiniAudioSpatial](demos/screenshots/lazarus/MiniAudio_Demo/_954_MiniAudioSpatial_screen.jpg)

### Lazarus · MP3_Demo（6 个）

**_990_MP3_HelloWorld — MP3 Hello World：最小自测，执行 MP3 编码 / 解码往返并显示结果（可选 SSE）。**

![lazarus _990_MP3_HelloWorld](demos/screenshots/lazarus/MP3_Demo/_990_MP3_HelloWorld_screen.jpg)

**_991_MP3_Encode — MP3 Encoder：把 WAV 编码为 MP3，可选择目标比特率。**

![lazarus _991_MP3_Encode](demos/screenshots/lazarus/MP3_Demo/_991_MP3_Encode_screen.jpg)

**_992_MP3_Decode — MP3 Decoder：把 MP3 解码还原为 WAV。**

![lazarus _992_MP3_Decode](demos/screenshots/lazarus/MP3_Demo/_992_MP3_Decode_screen.jpg)

**_993_MP3_Batch — MP3 Batch：按目录批量执行 MP3 转换。**

![lazarus _993_MP3_Batch](demos/screenshots/lazarus/MP3_Demo/_993_MP3_Batch_screen.jpg)

**_994_MP3_SimdLab — MP3 SIMD Lab：针对 SIMD 汇编内核做基准测试。**

![lazarus _994_MP3_SimdLab](demos/screenshots/lazarus/MP3_Demo/_994_MP3_SimdLab_screen.jpg)

**_995_MP3_BitrateCurve — MP3 Bitrate Curve：比较不同比特率下的文件字节量与失真曲线。**

![lazarus _995_MP3_BitrateCurve](demos/screenshots/lazarus/MP3_Demo/_995_MP3_BitrateCurve_screen.jpg)

### Lazarus · aac_demo（4 个）

**_996_AAC_HelloWorld — AAC Hello World：执行 AAC 编码、解码并测量，结果区显示 PASS。**

![lazarus _996_AAC_HelloWorld](demos/screenshots/lazarus/aac_demo/_996_AAC_HelloWorld_screen.jpg)

**_997_AAC_Encode — AAC Encode：把 PCM / WAV 编码为 AAC，可选目标比特率。**

![lazarus _997_AAC_Encode](demos/screenshots/lazarus/aac_demo/_997_AAC_Encode_screen.jpg)

**_998_AAC_Decode — AAC Decode：探测 ADTS 流并解码还原为 WAV。**

![lazarus _998_AAC_Decode](demos/screenshots/lazarus/aac_demo/_998_AAC_Decode_screen.jpg)

**_999_AAC_Probe — AAC ADTS Probe：检查 ADTS 帧并执行解码测量。**

![lazarus _999_AAC_Probe](demos/screenshots/lazarus/aac_demo/_999_AAC_Probe_screen.jpg)

### Lazarus · flac_demo（4 个）

**_990_FLAC_HelloWorld — FLAC Hello World：执行 FLAC 编码 / 解码往返自测。**

![lazarus _990_FLAC_HelloWorld](demos/screenshots/lazarus/flac_demo/_990_FLAC_HelloWorld_screen.jpg)

**_991_FLAC_Encode — FLAC Encode Workbench：把 WAV 编码为 FLAC，可调 Level 0..8、Block size 与 VORBIS_COMMENT。**

![lazarus _991_FLAC_Encode](demos/screenshots/lazarus/flac_demo/_991_FLAC_Encode_screen.jpg)

**_992_FLAC_Decode — FLAC Decode Workbench：读取 FLAC 头信息并解码为 WAV 验证。**

![lazarus _992_FLAC_Decode](demos/screenshots/lazarus/flac_demo/_992_FLAC_Decode_screen.jpg)

**_993_FLAC_LevelLab — FLAC Compression Level Lab：逐一测试压缩等级 0..8 并校验结果。**

![lazarus _993_FLAC_LevelLab](demos/screenshots/lazarus/flac_demo/_993_FLAC_LevelLab_screen.jpg)

### Lazarus · Opus_demo（1 个）

**_990_Opus_Studio — Opus CELT Codec Studio：选择声道、帧长（2.5/5/10/20 ms）与比特率，执行编码→解码往返并保存 packet 与测量结果。**

![lazarus _990_Opus_Studio](demos/screenshots/lazarus/Opus_demo/_990_Opus_Studio_screen.jpg)

---

## 授权与法律风险自评清单

> 本清单为工程自评，不构成法律意见，也不构成权利无瑕疵担保；使用或分发前请阅读根 `LICENSE`、`THIRD_PARTY_NOTICES.md` 与 `LICENSES/`。

- **根许可**：MIT（见根目录 `LICENSE`）；第三方组件（如有）保留其原许可。
- **源码再分发**：保留根 `LICENSE`、版权声明、源文件头归属与第三方许可提示；修改第三方文件须保留原声明并注明修改。
- **二进制与模型分发**：随包附带本仓库的许可与第三方声明；若 Release 附件包含第三方库/模型，按上游要求附带其许可全文与归属。
- **商业/闭源分发**：可保留版权与许可声明后使用原创部分；如包含 GPL/LGPL/专有第三方文件，须先逐项核对其义务并替换或取得授权。
- **专利与标准**：如涉及编解码、算法、模型或行业标准，仓库许可不授予专利许可，商业分发前自行做 FTO/专利评估。
- **无担保**：软件按“现状”提供，不附带适销性、特定用途适用性或不侵权担保，使用风险自担。
- **结论**：如不能接受上述任一残余风险，请先替换相关组件、取得授权或停止使用/分发。

## 关于作者

**老张（GitHub：PassByYou888）**

Z 系基础库与工具链的作者。做这个项目是为了把 C 社区广受欢迎的 miniaudio 以及 Z 系里成熟的音频栈完整带给 Pascal 社区，既保留原有工程能力，也让外部项目更容易按 `MA.*` 命名空间独立接入。

欢迎提 Issue、PR 或直接拿去集成。采用前请务必自行编译并验证你的实际场景。

**2026**，按个人需要持续维护；不承诺产品级 SLA。
