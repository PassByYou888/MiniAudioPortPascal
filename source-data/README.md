# MiniAudioPortPascal 数据源

本目录保留 MiniAudioPortPascal 用三步工具链生成时实际使用的原始输入，便于审计和复现。

## CodeBuilder 数据源

`codebuilder/MiniAudioPortPascal.code_cfg` 是 `SourceCodeBuilderTool` 本次使用的导出配置（原始文件名 `export.code_cfg`）。配置共 23 条规则：

- 从 `<core-lib>` 顶层 Z 基础库、`<core-lib>\Render\MiniAudio`、`<core-lib>\aac`、`<core-lib>\mp3`、`<core-lib>\flac`、`<core-lib>\Opus`、`<core-lib>\Render\Z.Sound.pas` 以及 `<core-lib>\ObjectData` 的支撑单元导出到 `src\`；
- 从 `<demos>` 的 Delphi demo 集与 `<demos>` 的 Lazarus demo 集收集 31 个界面 demo 及其 `Binary\` 音频素材到 `demos\`；
- 输出目录设为 `<repos>\MiniAudioPortPascal`，重写过滤包含 `.pas`、`.dpr`、`.dpk`、`.pp`、`.lpr`、`.inc`，并生成 `Z.Define.inc` 头文件。

配置中的盘符和绝对路径是本次构建环境的真实记录；换一台机器复现时，请按本机实际路径调整。

## PascalUnitRewriter 数据源

`pascal-unit-rewriter/` 保存本次命名空间改写的输入和模型：

- `job.json`：`PascalRewriteModelCli` 的任务单（schema `pascal-unit-rewrite/v1`），把 193 个 `Z.*` 单元和 include 映射为 `MA.*`，包含 193 条 `unit` 规则、0 条 `pattern`、0 条 `custom`。
- `MiniAudioPortPascal.OX2`：生成的工作区模型，可在 PascalUnitRewriteTool 的 GUI 中打开查看或继续编辑。
- `MiniAudioPortPascal_Model.OX2`：供 `PRP` 执行的模型，实测包含 `Unit`（193 条）、`Pattern`（0 条）、`Custom`（0 条）三个流。

`job.json` 与 `.OX2` 中保留了本次构建时的绝对路径（例如 `<repos>\MiniAudioPortPascal`、`<temp>\miniaudio_ma2\rewrite`）；仓库中的源码后来已经从 `Z.*` 改名为 `MA.*`，因此这些文件是本次生成的原始数据源记录，不能直接对当前 `MA.*` 源码树原样重跑。需要复现时，请先把原始 `Z.*` 源导出到新的暂存目录，再调整任务单中的输入 / 输出路径。
