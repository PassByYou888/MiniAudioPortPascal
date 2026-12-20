# MiniAudioPortPascal

> 中文版：[README.md](README.md) | English version: [README_en.md](README_en.md) | 演示与截图：[demos/README.md](demos/README.md) | 技术文档：[docs/README.md](docs/README.md) | LLM 索引：[llms.txt](llms.txt)

**完整保留 Z 体系强依赖的 MiniAudio Pascal 移植仓库：统一使用 `MA.*` 命名空间，内含基础框架、MP3 / AAC / FLAC / Opus 编解码库、MiniAudio 播放与引擎层，以及 31 个 Lazarus / Delphi 演示工程；MIT。**

> **作者的话**：Z 系里的音频能力很强，但原来的 `Z.*` 单元和整个基础库绑在一起，外部项目想直接借鉴时往往要连带理解一大片框架。这个仓库没有把 Z 体系剥掉，而是把 MiniAudio、四个编解码库和它们真正依赖的基础框架完整带出来，只把命名空间统一改成 `MA.*`，让它可以独立编译、独立演进，也方便和原 Z 体系并存。MIT 开源，欢迎直接拿去用、改、集成。

## 你现在在哪

第一次打开这个仓库，可以按下面的顺序往下看：

1. **[这个仓库有什么用](#这个仓库有什么用)** — 三分钟了解它包含什么、能做什么、适合谁。
2. **[界面截图](#界面截图)** — 先看 31 个演示中的代表性界面，确认是不是你要的音频栈。
3. **[仓库结构与使用](#仓库结构与使用)** — 看目录、最小接入方式和 pmmake 构建命令。
4. **[项目状态与边界](#项目状态与边界)** — 看本轮实测结果、兼容范围和没有验证的部分。

想直接看全部演示截图和 demo 清单，去 [demos/README.md](demos/README.md)；想读母体技术笔记，去 [docs/README.md](docs/README.md)；想让 AI 代理快速建立索引，把 [llms.txt](llms.txt) 交给它。

## 这个仓库有什么用

- **一站式 Pascal 音频栈**：在 `MA.MiniAudio.*` 的 MiniAudio Pascal API 之上，完整带入 `MA.MP3.*`、`MA.AAC.*`、`MA.FLAC.*`、`MA.Opus.*` 四个原生 Pascal 编解码库，以及 `MA.Sound` / `MA.Sound.MiniAudio` 高层声音适配层，可用于播放、采集、解码、编码、混音、空间音效和离线 PCM 渲染。
- **保留 Z 体系强依赖风格**：基础框架源码随仓库一起发布，包括 `MA.Core`、`MA.Define.inc`、ZDB / ObjectData / MediaCenter 等支撑单元；不剥离、不改写依赖架构，只把原来的 `Z.*` 单元与 include 前缀统一重命名为 `MA.*`，结构与原 Z 体系保持同构，便于对照和移植。
- **完整可编译的源码集**：`src/` 共 197 个文件 = 134 个 `.pas` + 59 个 `.inc` + 3 个 `.obj` + 1 个 `.s`。193 个 `Z.*` 源码 / include 已全部映射为 `MA.*`；`Z.MD5_32.obj`、`Z.MD5_64.obj` 与 `mp3_sse2_win64.obj` / `.s` 按链接原名保留。
- **双编译器演示与真实截图**：31 个界面 demo（20 个 Lazarus/FPC + 11 个 Delphi）覆盖 MiniAudio、MP3、AAC、FLAC、Opus，统一由 `pmmake` 生成 / 重构工程；仓库附带每个 demo 对应的 31 张界面截图，全部在 `demos/screenshots/`。
- **方便二次开发和 AI 接手**：原始母体的详细技术笔记收录在 `docs/`，`llms.txt` 提供面向大语言模型和自动化代理的仓库索引；`src/` 内部的单元前缀、include 和 demo 引用均已统一为 `MA.*`。

### 适用场景

- 需要在 Delphi 13 或 FPC 3.2.2 / Lazarus 4.8 工程里使用完整纯 Pascal 音频播放、采集、编解码、混音与空间音效引擎的桌面工具、命令行程序或服务端组件。
- 希望保留 Z 系基础库能力（流、容器、对象存储、日志等），但使用独立命名空间 `MA.*` 与原 Z 库并存或逐步迁移的移植项目。
- 需要参考、裁剪或验证 MiniAudio API、Windows / Linux / macOS / Android 音频后端桥接层（WASAPI / WinMM / ALSA / CoreAudio / AAudio / Null）以及 MP3 / AAC / FLAC / Opus 编解码桥接的工程。
- 作为学习纯 Pascal 音频引擎结构、统一命名空间改写和 pmmake 多工程构建的参考仓库。

如果你只需要单一编解码能力且不想引入基础框架，可以选择对应的独立组件仓库（[Z-MP3](https://github.com/PassByYou888/Z-MP3)、[Z-AAC](https://github.com/PassByYou888/Z-AAC)、[Z-Flac](https://github.com/PassByYou888/Z-Flac)、[Z-Opus](https://github.com/PassByYou888/Z-Opus)）；如果需要视频编解码、容器和媒体管线，应选择更大的媒体体系（如 Z-MediaKit）或 FFmpeg。本仓库的定位是**完整保留 Z 体系依赖的 MiniAudio 音频栈**，不是零依赖小库。

### 界面截图

下面是几个代表性界面，完整 31 张截图和按分组展示见 [demos/README.md](demos/README.md)。

| Delphi · MiniAudio Demo Center | Lazarus · MP3 Encode |
| --- | --- |
| ![Delphi MiniAudio Demo Center](demos/screenshots/delphi/MiniAudio_Demo/_950_MiniAudioDemoCenter_screen.png) | ![Lazarus MP3 Encode](demos/screenshots/lazarus/MP3_Demo/_991_MP3_Encode_screen.png) |
| **Lazarus · AAC Hello World** | **Lazarus · Opus Studio** |
| ![Lazarus AAC Hello World](demos/screenshots/lazarus/aac_demo/_996_AAC_HelloWorld_screen.png) | ![Lazarus Opus Studio](demos/screenshots/lazarus/Opus_demo/_990_Opus_Studio_screen.png) |

## 独立组件说明

MiniAudioPortPascal 最初来自 Z 系中的 `Z.MiniAudio.*`、`Z.Sound.MiniAudio` 以及母体的 MiniAudio Pascal 移植，同时依赖 Z 体系的 `Z.Core`、`Z.Define.inc`、ZDB / ObjectData / MediaCenter 和 MP3 / AAC / FLAC / Opus 编解码组件。它不是简单地“剥离 Z 系变成零依赖库”，而是把这些组件连同基础框架按原始强依赖关系完整打包，再通过 Pascal Unit Rewrite 把全部 `Z.*` 单元和 include 统一改名为 `MA.*`，使它成为一个可以独立放进 `src/` 编译、又保持 Z 系架构风格的完整音频项目。

本仓库**不是** Z 系官方上游，也不包含 Z 体系的所有模块；它包含的是 MiniAudio 音频栈所需的框架与编解码闭包。可以直接复制、修改、分发并集成，也可以作为原 Z 体系项目向 `MA.*` 命名空间迁移或并存的参考。

## 算法、著作权与专利说明

> 本节不是法律意见。商业使用请结合所在法域咨询专业律师。

- **著作权与许可**：本仓库的原有封装、整合、演示采集与文档按根目录 [`LICENSE`](LICENSE) 中的 MIT 许可证发布（Copyright (c) 2026 老张）；再分发时需保留版权声明与许可声明。MiniAudio 部分是对 [mackron/miniaudio](https://github.com/mackron/miniaudio) 0.11.26 公开 API 的 Pascal 移植，原有移植与注释由作者编写；各编解码库的来源与实现说明见 `docs/miniaudio.md`、`docs/mp3.md`、`docs/aac.md`、`docs/flac.md`、`docs/opus.md`。
- **格式与实现**：仓库涉及 WAV、MP3（MPEG-1/2/2.5 Layer III 等）、AAC-LC（ADTS / M4A）、FLAC、Opus（CELT-only / Ogg Opus）、RIFF、Ogg 等公开格式；仓库不附带 ISO/IEC、IETF 等标准文本，仅包含互操作所需的实现代码与数据表。各编解码库的完整能力与子集限制以对应 `docs/*.md` 为准。
- **算法**：滤波、重采样、MDCT / IMDCT、Huffman、量化、混音、空间化等均为公开的数学与工程方法；著作权通常保护具体代码表达，不延及抽象算法、数学公式或格式思想，不同法域的具体认定不同。
- **专利**：不同格式的专利状态不同。就作者所知，Fraunhofer 的 MP3 主要相关专利已到期；AAC **不是免版税标准**，商业分发 AAC 编解码器在部分国家/地区可能需要 Via LA 等专利池许可，作者不提供任何专利许可（MIT 仅涉及代码著作权）；FLAC 与 Opus 设计为免版税开放标准，但专利具有地域性和时效性，作者无法对任何国家或地区的专利状况作保证。计划大规模商业分发、硬件嵌入或进入专利活跃市场前，请自行检索专利或咨询专业律师；详细说明见各 `docs/*.md`。
- **名称与标识**：`MiniAudioPortPascal`、`MiniAudio`、`Z`、`MA`、`MP3`、`AAC`、`FLAC`、`Opus` 等名称仅用于说明来源或格式兼容性，不代表 mackron、Xiph.Org、IETF、ISO/IEC、Fraunhofer、Dolby 或任何专利池的官方认证、赞助或背书。
- **无担保**：本项目按“现状”提供，不提供任何明示或暗示担保，使用风险由使用者自行承担，详见 [`LICENSE`](LICENSE)。

## 仓库结构与使用

```text
src/                             库本体（MA.* 命名空间，134 个 .pas + 59 个 .inc + 3 个 .obj + 1 个 .s）
demos/                           31 个界面 demo 与构建脚本
  pmmake.pms                     生成 / 重构全部 .lpi 与 .dproj 并构建
  README.md / README_en.md       demo 清单、构建说明与 31 张界面截图
  screenshots/                   31 张 demo 界面截图（delphi/ 与 lazarus/ 分组）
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

## 项目状态与边界

- **本轮编译验证（2026-12-20，Windows x64）**：
  - 第 1 步：`SourceCodeBuilderTool` 从母体的 MiniAudio、AAC、MP3、FLAC、Opus 源库、顶层 Z 基础库及 Sound 适配闭包导出，共 197 个 `src/` 文件；收集 Delphi 与 FPC 两组对应 demo 到 `demos/`。
  - 第 2 步：`pmmake` 重建 31 个 demo 工程，基线编译 **31/31 通过**（20 LPI + 11 DPROJ；FPC 3.2.2 / Lazarus 4.8 与 Delphi 13 Win64）。
  - 第 3 步：`PascalRewriteModelCli` + `PRP` 将 193 个 `Z.*` 单元 / include 重命名为 `MA.*`，同步更新库与 demo 的 `unit`、`uses`、`{$I}` 引用；`PRP` 日志以 `done.` 结束。
  - 第 4 步：`pmmake` 再次重建 31 个工程，重命名后编译 **31/31 通过**。
  - 本轮按用户要求**只做编译测试，不做运行测试**；demo 的运行时行为、各平台后端和编解码数值回归不在本轮结论内。
- **截图与素材**：`demos/screenshots/` 收录来自 S 盘 Delphi demo 和 Q 盘 Lazarus demo 的 31 张已有界面截图；`demos/**/Binary/` 只保留音频素材，不包含 `.exe`、`.log` 等编译或运行产物。截图界面文字保留原 demo 的 `Z.*` 标题与提示文本，与当前 `MA.*` 单元命名空间的对应关系见文档说明。
- **Demo 源码兼容修正**：S 盘 Delphi MP3 的 5 个窗体仍调用旧 API 名（`MP3ProbeWavSize` / `MP3ReadWav` / `MP3ProbeMp3`），已与当前 `MA.MP3` 和 Q 盘 FPC demo 对齐，改为带 `File` 后缀的 `MP3ProbeWavSizeFile` / `MP3ReadWavFile` / `MP3ProbeMp3File`。
- **跨平台与依赖边界**：Windows 后端（WASAPI / WinMM）以及 FPC / Delphi Win64 编译链已验证；其他平台后端源码随库提供，但需要自行按 `docs/miniaudio-platforms.md` 配置并验证。部分高层单元（如 `MA.Sound` / `MA.Sound.MiniAudio`）依赖随仓库提供的 ZDB / MediaCenter / ObjectData 支撑单元。
- **未承诺项**：不承诺产品级 SLA 或长期兼容性；没有在 macOS、Linux、Android 或移动端完成运行验证。`docs/` 中的技术笔记保留母体原始 `Z.*` 和旧目录写法，阅读时可按 `Z.` → `MA.` 对应到本仓库单元。

## 许可证

**MIT**，见根目录 [`LICENSE`](LICENSE)。可自由使用、复制、修改、合并、发布、分发、再许可和销售；再分发时保留版权声明与许可声明即可。专利许可不在 MIT 范围内。

## 关于作者

**老张（GitHub：PassByYou888）**

Z 系基础库与工具链的作者。做这个项目是为了把 Z 系里成熟的 MiniAudio 音频栈完整带给 Pascal 社区，既保留原有工程能力，也让外部项目更容易按 `MA.*` 命名空间独立接入。

欢迎提 Issue、PR 或直接拿去集成。采用前请务必自行编译并验证你的实际场景。

**2026**，按个人需要持续维护；不承诺产品级 SLA。