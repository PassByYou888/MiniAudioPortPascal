# 文档索引

> 中文版：[README.md](README.md) | English version: [README_en.md](README_en.md) | 仓库总览：[../README.md](../README.md) | 演示与截图：[../demos/README.md](../demos/README.md) | LLM 索引：[../llms.txt](../llms.txt)

本目录收录母体音频库的原始技术笔记，内容保持原样（仍使用原来的 `Z.*` 单元名和旧盘符路径写法）；在本仓库中所有 `Z.*` 单元与 include 对应 `MA.*`，例如 `Z.MiniAudio.Engine.pas` → `src\MA.MiniAudio.Engine.pas`、`Z.MP3.pas` → `src\MA.MP3.pas`。

| 文件 | 内容 |
| --- | --- |
| [`miniaudio.md`](miniaudio.md) | MiniAudio Pascal 移植总览：API、单元清单、构建矩阵、测试与限制 |
| [`miniaudio-coverage.md`](miniaudio-coverage.md) | MiniAudio 功能覆盖范围与未覆盖项 |
| [`miniaudio-platforms.md`](miniaudio-platforms.md) | 各平台后端链接细节与平台说明 |
| [`mp3.md`](mp3.md) | MP3 编解码库技术笔记（`MA.MP3.*`） |
| [`aac.md`](aac.md) | AAC 编解码库技术笔记（`MA.AAC.*`） |
| [`flac.md`](flac.md) | FLAC 编解码库技术笔记（`MA.FLAC.*`） |
| [`opus.md`](opus.md) | Opus 编解码库技术笔记（`MA.Opus.*`） |

演示工程与构建步骤见 [`../demos/README.md`](../demos/README.md)，31 张界面截图见仓库首页 [`../README.md`](../README.md#全部-demo-界面截图) 末尾；仓库总览见 [`../README.md`](../README.md)；面向大语言模型的仓库索引见 [`../llms.txt`](../llms.txt)。