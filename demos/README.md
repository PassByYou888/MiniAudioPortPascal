# MiniAudioPortPascal 演示程序

> 中文版：[README.md](README.md) | English version: [README_en.md](README_en.md) | 仓库总览：[../README.md](../README.md) | 技术文档：[../docs/README.md](../docs/README.md) | LLM 索引：[../llms.txt](../llms.txt)

本目录包含 31 个界面 demo：Delphi/VCL 11 个（5 个 MiniAudio + 6 个 MP3），Lazarus/LCL 20 个（5 个 MiniAudio + 6 个 MP3 + 4 个 AAC + 4 个 FLAC + 1 个 Opus）。源码来自母体的 Delphi demo 集和 Lazarus demo 集，已统一引用 `MA.*` 单元，并由本目录的 `pmmake.pms` 生成 / 维护全部 `.lpi` / `.dproj`。

`demos/screenshots/` 收录了 31 张对应 demo 的界面截图（Delphi 截图来自原 Delphi demo 集，Lazarus 截图来自原 Lazarus demo 集），下文按分组直接展示。截图中的界面标题和日志文字保留了原 demo 的 `Z.*` 字样，这与仓库当前使用的 `MA.*` 单元命名空间是同一套功能的迁移前后对应关系。

## Demo 列表

| 框架 | 分组 | Demo |
| --- | --- | --- |
| Delphi / VCL | `MiniAudio_Demo` | `_950_MiniAudioDemoCenter`、`_951_MiniAudioHello`、`_952_MiniAudioPlayer`、`_953_MiniAudioSynth`、`_954_MiniAudioSpatial` |
| Delphi / VCL | `MP3_Demo` | `_990_MP3_HelloWorld`、`_991_MP3_Encode`、`_992_MP3_Decode`、`_993_MP3_Batch`、`_994_MP3_SimdLab`、`_995_MP3_BitrateCurve` |
| Lazarus / LCL | `MiniAudio_Demo` | `_950_MiniAudioDemoCenter`、`_951_MiniAudioHello`、`_952_MiniAudioPlayer`、`_953_MiniAudioSynth`、`_954_MiniAudioSpatial` |
| Lazarus / LCL | `MP3_Demo` | `_990_MP3_HelloWorld`、`_991_MP3_Encode`、`_992_MP3_Decode`、`_993_MP3_Batch`、`_994_MP3_SimdLab`、`_995_MP3_BitrateCurve` |
| Lazarus / LCL | `aac_demo` | `_996_AAC_HelloWorld`、`_997_AAC_Encode`、`_998_AAC_Decode`、`_999_AAC_Probe` |
| Lazarus / LCL | `flac_demo` | `_990_FLAC_HelloWorld`、`_991_FLAC_Encode`、`_992_FLAC_Decode`、`_993_FLAC_LevelLab` |
| Lazarus / LCL | `Opus_demo` | `_990_Opus_Studio` |

每个分组下：

- Delphi 项目位于 `delphi\<分组>\<项目>\*.dpr`，旁有同名 `.dproj`、`.dfm`、`.pas` 及 `.res` / `.rc` 资源；
- Lazarus 项目位于 `lazarus\<分组>\<项目>\*.lpr`，旁有同名 `.lpi`、`.lfm`、`.pas`；
- 共享辅助单元位于 `MiniAudio_Demo\Common\_950_Kit.pas` 和 `MP3_Demo\_MP3_Demo_Common.pas`、`aac_demo\_AAC_Demo_Common.pas`、`flac_demo\_FLAC_Demo_Common.pas`、`Opus_demo\_Opus_Demo_Common.pas`；
- `Binary\` 仅保存 demo 使用的音频素材（`.wav` / `.mp3` / `.aac` / `.flac` / `.opus` / `.zpk`），不包含 `.exe`、`.log` 等编译或运行产物。

## 界面截图

### Delphi · MiniAudio_Demo（5 个）

| `_950_MiniAudioDemoCenter` | `_951_MiniAudioHello` |
| --- | --- |
| ![Delphi _950_MiniAudioDemoCenter](screenshots/delphi/MiniAudio_Demo/_950_MiniAudioDemoCenter_screen.png) | ![Delphi _951_MiniAudioHello](screenshots/delphi/MiniAudio_Demo/_951_MiniAudioHello_screen.png) |
| **`_952_MiniAudioPlayer`** | **`_953_MiniAudioSynth`** |
| ![Delphi _952_MiniAudioPlayer](screenshots/delphi/MiniAudio_Demo/_952_MiniAudioPlayer_screen.png) | ![Delphi _953_MiniAudioSynth](screenshots/delphi/MiniAudio_Demo/_953_MiniAudioSynth_screen.png) |
| **`_954_MiniAudioSpatial`** | |
| ![Delphi _954_MiniAudioSpatial](screenshots/delphi/MiniAudio_Demo/_954_MiniAudioSpatial_screen.png) | |

### Delphi · MP3_Demo（6 个）

| `_990_MP3_HelloWorld` | `_991_MP3_Encode` |
| --- | --- |
| ![Delphi _990_MP3_HelloWorld](screenshots/delphi/MP3_Demo/_990_MP3_HelloWorld_screen.png) | ![Delphi _991_MP3_Encode](screenshots/delphi/MP3_Demo/_991_MP3_Encode_screen.png) |
| **`_992_MP3_Decode`** | **`_993_MP3_Batch`** |
| ![Delphi _992_MP3_Decode](screenshots/delphi/MP3_Demo/_992_MP3_Decode_screen.png) | ![Delphi _993_MP3_Batch](screenshots/delphi/MP3_Demo/_993_MP3_Batch_screen.png) |
| **`_994_MP3_SimdLab`** | **`_995_MP3_BitrateCurve`** |
| ![Delphi _994_MP3_SimdLab](screenshots/delphi/MP3_Demo/_994_MP3_SimdLab_screen.png) | ![Delphi _995_MP3_BitrateCurve](screenshots/delphi/MP3_Demo/_995_MP3_BitrateCurve_screen.png) |

### Lazarus · MiniAudio_Demo（5 个）

| `_950_MiniAudioDemoCenter` | `_951_MiniAudioHello` |
| --- | --- |
| ![Lazarus _950_MiniAudioDemoCenter](screenshots/lazarus/MiniAudio_Demo/_950_MiniAudioDemoCenter_screen.png) | ![Lazarus _951_MiniAudioHello](screenshots/lazarus/MiniAudio_Demo/_951_MiniAudioHello_screen.png) |
| **`_952_MiniAudioPlayer`** | **`_953_MiniAudioSynth`** |
| ![Lazarus _952_MiniAudioPlayer](screenshots/lazarus/MiniAudio_Demo/_952_MiniAudioPlayer_screen.png) | ![Lazarus _953_MiniAudioSynth](screenshots/lazarus/MiniAudio_Demo/_953_MiniAudioSynth_screen.png) |
| **`_954_MiniAudioSpatial`** | |
| ![Lazarus _954_MiniAudioSpatial](screenshots/lazarus/MiniAudio_Demo/_954_MiniAudioSpatial_screen.png) | |

### Lazarus · MP3_Demo（6 个）

| `_990_MP3_HelloWorld` | `_991_MP3_Encode` |
| --- | --- |
| ![Lazarus _990_MP3_HelloWorld](screenshots/lazarus/MP3_Demo/_990_MP3_HelloWorld_screen.png) | ![Lazarus _991_MP3_Encode](screenshots/lazarus/MP3_Demo/_991_MP3_Encode_screen.png) |
| **`_992_MP3_Decode`** | **`_993_MP3_Batch`** |
| ![Lazarus _992_MP3_Decode](screenshots/lazarus/MP3_Demo/_992_MP3_Decode_screen.png) | ![Lazarus _993_MP3_Batch](screenshots/lazarus/MP3_Demo/_993_MP3_Batch_screen.png) |
| **`_994_MP3_SimdLab`** | **`_995_MP3_BitrateCurve`** |
| ![Lazarus _994_MP3_SimdLab](screenshots/lazarus/MP3_Demo/_994_MP3_SimdLab_screen.png) | ![Lazarus _995_MP3_BitrateCurve](screenshots/lazarus/MP3_Demo/_995_MP3_BitrateCurve_screen.png) |

### Lazarus · aac_demo（4 个）

| `_996_AAC_HelloWorld` | `_997_AAC_Encode` |
| --- | --- |
| ![Lazarus _996_AAC_HelloWorld](screenshots/lazarus/aac_demo/_996_AAC_HelloWorld_screen.png) | ![Lazarus _997_AAC_Encode](screenshots/lazarus/aac_demo/_997_AAC_Encode_screen.png) |
| **`_998_AAC_Decode`** | **`_999_AAC_Probe`** |
| ![Lazarus _998_AAC_Decode](screenshots/lazarus/aac_demo/_998_AAC_Decode_screen.png) | ![Lazarus _999_AAC_Probe](screenshots/lazarus/aac_demo/_999_AAC_Probe_screen.png) |

### Lazarus · flac_demo（4 个）

| `_990_FLAC_HelloWorld` | `_991_FLAC_Encode` |
| --- | --- |
| ![Lazarus _990_FLAC_HelloWorld](screenshots/lazarus/flac_demo/_990_FLAC_HelloWorld_screen.png) | ![Lazarus _991_FLAC_Encode](screenshots/lazarus/flac_demo/_991_FLAC_Encode_screen.png) |
| **`_992_FLAC_Decode`** | **`_993_FLAC_LevelLab`** |
| ![Lazarus _992_FLAC_Decode](screenshots/lazarus/flac_demo/_992_FLAC_Decode_screen.png) | ![Lazarus _993_FLAC_LevelLab](screenshots/lazarus/flac_demo/_993_FLAC_LevelLab_screen.png) |

### Lazarus · Opus_demo（1 个）

| `_990_Opus_Studio` |
| --- |
| ![Lazarus _990_Opus_Studio](screenshots/lazarus/Opus_demo/_990_Opus_Studio_screen.png) |

## 用 Pascal Make 生成并构建全部工程

仓库内已提交生成好的 `.lpi` / `.dproj`；需要重建时使用 `pmmake`：

```bat
:: 只生成 / 重构 20 个 .lpi + 11 个 .dproj（不编译）
pmmake demos\pmmake.pms

:: 生成并编译全部 31 个工程（Release；只编译，不运行）
set DCC_UnitSearchPath=<仓库路径>\src;<仓库路径>\demos\delphi\MP3_Demo
pmmake demos\pmmake.pms --build --mode=Release
```

- **Lazarus**：`pmmake.pms` 的 `unitpath` 含 `..\src` 及五个分组共享单元目录，生成的 `.lpi` 会把它们换算为相对 `OtherUnitFiles`；输出目录为 `demos\bin\lazarus`，中间单元在 `demos\build\lazarus\<项目>`。
- **Delphi**：保持 `emitpaths = off`，`.dproj` 不写库搜索路径。构建前请把 `<仓库路径>\src` 和 `<仓库路径>\demos\delphi\MP3_Demo` 加入 Delphi 全局 Library path，或通过 `DCC_UnitSearchPath` 环境变量提供（建议使用绝对路径）。输出目录为 `demos\bin\delphi`，DCU 在 `demos\build\delphi\<项目>`。
- `.gitignore` 已忽略 `demos\bin`、`demos\build`、`demos\Temp` 与编译器中间产物；请在本地副本或临时目录中做完整编译验收，保持仓库干净。

## 在 IDE 中打开单个工程

- Lazarus：打开 `demos\lazarus\<分组>\<项目>\<项目>.lpi`。
- Delphi：打开 `demos\delphi\<分组>\<项目>\<项目>.dproj`（先配置好全局 Library path 或 `DCC_UnitSearchPath`）。

## 本轮验证记录

2026-12-20 在 Windows x64（AIBASE1）上完成：

1. `pmmake demos\pmmake.pms` 生成 31 个工程（20 LPI + 11 DPROJ，0 失败）。
2. `PRP` 重命名前基线编译：**31/31 通过**。
3. `PRP` 执行 `Z.*` → `MA.*` 重命名（193 个库单元 / include，同时更新 demo 的 `uses`、`unit`、`{$I}`）后，再次执行 `pmmake demos\pmmake.pms` 重建工程。
4. 重命名后编译：**31/31 通过**（FPC 3.2.2 / Lazarus 4.8；Delphi 13 / Studio 37.0 Win64）。
5. 按要求**只编译、不运行**；未执行 demo 的运行时功能测试。

说明：原 Delphi MP3 demo 的窗体源码原本调用旧 API 名 `MP3ProbeWavSize` / `MP3ReadWav` / `MP3ProbeMp3`，已与当前库及原 Lazarus MP3 demo 对齐，在仓库中改为 `MP3ProbeWavSizeFile` / `MP3ReadWavFile` / `MP3ProbeMp3File`。