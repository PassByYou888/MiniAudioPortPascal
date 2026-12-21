# MiniAudioPortPascal 平台、编译器与兼容性统一规范

> 适用项目：`MiniAudioPortPascal`（GitHub：`PassByYou888/MiniAudioPortPascal`）
> 规范版本：Z 系 GitHub 开源项目《平台与编译器兼容性统一规范》v1.0（2026-12-21）
> 整理基线：`main` 分支提交 `b2379dd`（整理前 HEAD）；证据来自仓库 README、`docs/`、`THIRD_PARTY_NOTICES.md` 与本次文件扫描。

## 1. 规范摘要

- 项目定位：Object Pascal 音频引擎与编解码移植库（MiniAudio 0.11.26 移植）
- 实现语言：Object Pascal（Delphi 与 FPC Delphi 模式）
- 已验证平台与编译器：见第 3 节（只列仓库有记录者）。
- 源码设计或可移植目标：1 条，见第 4 节。
- 明确不支持或未实测：2 条，见第 4 节。
- 统一结论：Windows x64 上 FPC 3.2.2 与 Delphi 13 共 31/31 编译通过（未运行）；其他平台后端源码随库提供但未验证。

## 2. 兼容性分级图例

- L1 运行级验证：已在目标 OS/CPU 上编译并实际运行测试、演示或自测通过。
- L2 编译级验证：已在目标 OS/CPU 上编译链接通过，但未运行或仅少量运行。
- L3 源码可用、未记录实测：源码或构建脚本面向该目标，但仓库内没有可核实的构建/运行记录；对外不宣称已支持。
- L4 明确不支持/不适用：编译期拒绝、文档明确不支持或不在项目职责范围。

## 3. 已验证环境

- Windows x64：FPC 3.2.2 / Lazarus 4.8 与 Delphi 13 Win64 编译 31/31 通过；仅编译，不做运行验证。
- Windows 后端：WASAPI / WinMM 后端源码随库提供，属于已验证的编译链。

## 4. 源码设计目标、未验证平台与不支持项

源码设计或可移植目标：

- 源码另提供 ALSA（Linux）、CoreAudio（macOS）、AAudio（Android）、Null 后端分支；README 说明其他平台后端源码随库提供，但需按 `docs/miniaudio-platforms.md` 配置并自行验证。

未验证或明确不支持：

- Linux、macOS、Android、FreeBSD、移动端：未完成运行验证。
- 任何依赖第三方 DLL 才能工作的音频输出方案不在本库内。

## 5. 编译器、语言模式与构建链

- 同一份源码支持 FPC 3.2.2（Lazarus 4.8）与 Delphi 13（Win64）。
- 核心移植层为 35 个 `MA.MiniAudio.*.pas` 单元，约 22,675 行纯 Pascal；部分高层单元依赖随仓库提供的 ZDB / MediaCenter / ObjectData 支撑单元。

## 6. 运行时与外部依赖

- 无强制外部音频 DLL；Windows 用系统 WASAPI / WinMM。
- 高层 `MA.Sound` / `MA.Sound.MiniAudio` 依赖随仓的 ZDB / MediaCenter / ObjectData 支撑单元。

## 7. 兼容性边界与已知限制

- README 明确不承诺产品级 SLA 或长期兼容性；本轮只完成编译测试，未运行音频后端。
- 纯 Pascal 实现覆盖部分编解码子集，具体能力以 `docs/*.md` 为准。

## 8. 构建与验证入口

- 把 `src` 加入 Delphi / FPC 单元搜索路径；使用 Lazarus 打开示例工程或按 README 的命令行构建。
- 只取所需单元即可；高层播放/录音示例按 `docs` 说明加入依赖。

## 9. 复核记录与维护规则

- 本文件整理日期：2026-12-21；整理前基线提交：`b2379dd`。
- 本次整理只新增说明文档，不改动源码、工程文件或构建脚本，不把 L2/L3 结论升级为运行级验证。
- 若在目标平台完成真实运行验证，请补充：OS 与版本、CPU 架构、编译器与版本、构建命令、运行或自测结果、日期，再把相应目标从 L2/L3 上调。
- 新增目标平台、编译器版本或条件编译分支时，须同步更新本文件与 README；若只记录理论可移植性，必须明确标注 L3 而非“已支持”。
