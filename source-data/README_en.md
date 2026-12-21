# MiniAudioPortPascal source data

This directory keeps the original inputs actually used when MiniAudioPortPascal was generated with the three-step toolchain, for auditing and reproducibility.

## CodeBuilder source

`codebuilder/MiniAudioPortPascal.code_cfg` is the export configuration used by `SourceCodeBuilderTool` in this build (originally named `export.code_cfg`). It contains 23 rules:

- export the top-level Z foundation units from `<core-lib>`, plus `<core-lib>\Render\MiniAudio`, `<core-lib>\aac`, `<core-lib>\mp3`, `<core-lib>\flac`, `<core-lib>\Opus`, `<core-lib>\Render\Z.Sound.pas` and the support units in `<core-lib>\ObjectData`, into `src\`;
- collect the 31 GUI demos and their `Binary\` audio assets from the Delphi demo set on `<demos>` and the Lazarus demo set on `<demos>` into `demos\`;
- set the output directory to `<repos>\MiniAudioPortPascal`, rewrite filters including `.pas`, `.dpr`, `.dpk`, `.pp`, `.lpr` and `.inc`, and generate the `Z.Define.inc` header.

The drive letters and absolute paths in this file are the real build environment; adjust them for another machine when reproducing the export.

## PascalUnitRewriter source

`pascal-unit-rewriter/` contains the inputs and models for the namespace rewrite:

- `job.json`: the `PascalRewriteModelCli` job spec (schema `pascal-unit-rewrite/v1`) mapping 193 `Z.*` units and includes to `MA.*`, with 193 `unit` rules, 0 `pattern` rules and 0 `custom` rules.
- `MiniAudioPortPascal.OX2`: the generated workspace model, openable in the PascalUnitRewriteTool GUI for inspection or further editing.
- `MiniAudioPortPascal_Model.OX2`: the execution model consumed by `PRP`; it contains three streams: `Unit` (193 items), `Pattern` (0 items) and `Custom` (0 items).

`job.json` and the `.OX2` files keep the absolute paths from this build (for example `<repos>\MiniAudioPortPascal` and `<temp>\miniaudio_ma2\rewrite`). The repository sources were later renamed from `Z.*` to `MA.*`, so these files are a record of the original inputs, not a job that can be re-run unchanged against the current `MA.*` tree. To reproduce, export the original `Z.*` sources to a fresh staging directory and adjust the input / output paths in the job spec first.
