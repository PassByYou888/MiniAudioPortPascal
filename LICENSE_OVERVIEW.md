# MiniAudioPortPascal 许可协议统一说明

> 适用项目：`MiniAudioPortPascal`（GitHub：`PassByYou888/MiniAudioPortPascal`）
> 规范版本：Z 系 GitHub 开源项目《许可协议统一规范》v1.0（2026-12-21）
> 整理基线：`main` 分支提交 `b2379dd`（整理前 HEAD）；本文件只汇总许可事实，不替代根 `LICENSE` 与第三方许可原文，也不构成法律意见。

## 1. 结论速览

- 项目定位：Object Pascal 音频引擎与编解码移植库（MiniAudio 0.11.26 移植）
- 根许可：**MIT（原创封装、移植与文档）**
- SPDX 标识：`MIT`
- 版权归属：Copyright (c) 2026 老张（PassByYou888）；上游与第三方组件版权归各权利人
- 根许可全文：`LICENSE`（MIT）
- 第三方材料登记：无独立 `THIRD_PARTY_NOTICES.md` 或 `LICENSES/`；第三方组件在 README 许可段列明
- 许可结构：MIT 主许可 + 随仓第三方/历史来源组件原许可
- 商业分发关注度：**中**。根许可 MIT，但随仓闭包含多个未附独立全文的第三方组件与 AAC 专利敏感格式。

## 2. 原创部分与许可范围

本仓库的封装、整合、演示采集与文档按 MIT 发布；MiniAudio 部分是针对 mackron/miniaudio 0.11.26 公开 API 的 Pascal 移植，Pascal 移植代码由作者编写。

## 3. 第三方组件与派生来源

- MiniAudio 0.11.26：上游 mackron/miniaudio 为 Unlicense / MIT-0 双许可；上游使用的 stb_vorbis、dr_wav 等子模块按各自上游许可保留声明。
- `MA.Delphi.JsonDataObjects.pas`：JsonDataObjects（MIT，Copyright (c) 2015-2016 Andreas Hausladen）。
- `MA.MD5.pas` 及汇编：Peter Sawatzki / Maxim Masiutin 的公开工作，MPL-2.0 或 LGPL-3.0-or-later 双许可。
- `MA.AES.pas`（历史来源注释：EldoS / Alexander Ionov）与 `MA.Int128.pas`（历史来源注释：eStreamSoftware/delphi-int128）；`MA.Cipher.imp_TBlowfish.inc`（mbed TLS 移植，Apache-2.0，ARM Limited）；`MA.Cipher.imp_TSerpent.inc`（Serpent 官方参考实现移植，上游未附明确许可，列为残余风险）；`MA.Snappy_Pas.pas`（Google Snappy 算法实现，BSD-3-Clause）。

## 4. 非代码资产、预编译产物与外部依赖

- 无随仓模型或字体资源；演示与测试音频为自生成或仓库内测试样例，原始许可未额外留档。
- 不包含 BASS 等专有库；音频格式实现为源码，不随附外部编解码 DLL。

## 5. 专利、标准与名称

- AAC 不是免版税标准；Fraunhofer、Dolby、Sony、Nokia、Philips、ETRI、AT&T 等持有 AAC 相关专利，商业分发 AAC 编解码器可能需 Via LA 等专利池许可。
- MP3 主要相关专利据作者所知已到期；FLAC 与 Opus 设计为免版税开放标准，但专利具有地域性与时效性，作者不作保证。
- MIT 仅涉及代码著作权，不提供任何专利许可。

## 6. 分发义务与使用前自评

- 分发源码或二进制前：保留 `LICENSE`、版权声明与源文件头归属；本仓库目前没有独立 `THIRD_PARTY_NOTICES.md` 或 `LICENSES/`，正式分发前须按第 7 节补齐第三方声明与全文。如项目为 GPL 许可，须按 GPLv3 提供对应源码并沿用同一许可。
- 修改第三方文件时：保留原版权头与许可声明，并注明修改内容与日期。
- 商业分发、闭源集成、应用商店或硬件内置前：逐项核对第 3、4、5 节的第三方条款与专利状态；GPL 项目不得把衍生作品改为闭源专有许可。
- 不接受任一残余风险时：先替换相关组件或取得授权，否则不要使用或分发。

## 7. 残余风险与待办

- `MA.AES.pas`、`MA.Int128.pas` 保留历史来源注释，许可状态需继续复核；`MA.Cipher.imp_TSerpent.inc` 上游未附明确许可文本。
- 第三方组件只在 README 声明，未附统一清单与许可全文目录。
- 没有在 macOS、Linux、Android 或移动端完成运行验证；仅 Windows 后端与 Win64 编译链已验证。
- AAC 商业分发存在专利许可风险。

## 8. 维护规则

- 根 `LICENSE` 是根许可的唯一权威文本；本文件只做汇总，冲突时以根许可与第三方原文为准。
- 新增或升级第三方代码、资源、预编译产物时，同步更新 `THIRD_PARTY_NOTICES.md`、`LICENSES/`、源文件头与本文件。
- 第三方许可不得被根许可覆盖或重写；不得删除上游版权头与许可文本。
- 修改本文件须更新整理日期与基线提交。

## 9. 声明

本文件不构成法律意见，不提供专利 FTO 分析，也不构成权利无瑕疵担保。采用前请按自身使用场景核对全部许可原文；有商业或合规疑问时咨询专业律师。
