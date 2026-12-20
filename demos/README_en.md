# MiniAudioPortPascal demos

> Chinese version: [README.md](README.md) | English version: [README_en.md](README_en.md) | Repository overview: [../README_en.md](../README_en.md) | Technical notes: [../docs/README_en.md](../docs/README_en.md) | LLM index: [../llms.txt](../llms.txt)

This folder contains 31 GUI demos: 11 Delphi/VCL (5 MiniAudio + 6 MP3) and 20 Lazarus/LCL (5 MiniAudio + 6 MP3 + 4 AAC + 4 FLAC + 1 Opus). Sources were collected from the matching demos in the original Delphi and Lazarus demo sets, migrated to the `MA.*` units, and their `.lpi` / `.dproj` files are generated and maintained by `demos\pmmake.pms`.

`demos/screenshots/` contains 31 matching UI screenshots (Delphi screenshots from the original Delphi demo set, Lazarus screenshots from the original Lazarus demo set), all converted to JPG at quality 50 (the original PNGs were deleted). To keep the front page readable, **all 31 screenshots are shown directly at the end of the root README with a per-image caption**: [../README_en.md#all-demo-screenshots](../README_en.md#all-demo-screenshots). UI titles and log text in the screenshots keep the original demo `Z.*` wording; they show the same demos before the unit namespace was renamed to `MA.*`.

## Demo list

| Framework | Group | Demos |
| --- | --- | --- |
| Delphi / VCL | `MiniAudio_Demo` | `_950_MiniAudioDemoCenter`, `_951_MiniAudioHello`, `_952_MiniAudioPlayer`, `_953_MiniAudioSynth`, `_954_MiniAudioSpatial` |
| Delphi / VCL | `MP3_Demo` | `_990_MP3_HelloWorld`, `_991_MP3_Encode`, `_992_MP3_Decode`, `_993_MP3_Batch`, `_994_MP3_SimdLab`, `_995_MP3_BitrateCurve` |
| Lazarus / LCL | `MiniAudio_Demo` | `_950_MiniAudioDemoCenter`, `_951_MiniAudioHello`, `_952_MiniAudioPlayer`, `_953_MiniAudioSynth`, `_954_MiniAudioSpatial` |
| Lazarus / LCL | `MP3_Demo` | `_990_MP3_HelloWorld`, `_991_MP3_Encode`, `_992_MP3_Decode`, `_993_MP3_Batch`, `_994_MP3_SimdLab`, `_995_MP3_BitrateCurve` |
| Lazarus / LCL | `aac_demo` | `_996_AAC_HelloWorld`, `_997_AAC_Encode`, `_998_AAC_Decode`, `_999_AAC_Probe` |
| Lazarus / LCL | `flac_demo` | `_990_FLAC_HelloWorld`, `_991_FLAC_Encode`, `_992_FLAC_Decode`, `_993_FLAC_LevelLab` |
| Lazarus / LCL | `Opus_demo` | `_990_Opus_Studio` |

Per group:

- Delphi projects live in `delphi\<group>\<project>\*.dpr` with a sibling `.dproj`, `.dfm`, `.pas`, and `.res` / `.rc` resources.
- Lazarus projects live in `lazarus\<group>\<project>\*.lpr` with a sibling `.lpi`, `.lfm`, and `.pas`.
- Shared helper units live in `MiniAudio_Demo\Common\_950_Kit.pas` and `MP3_Demo\_MP3_Demo_Common.pas`, `aac_demo\_AAC_Demo_Common.pas`, `flac_demo\_FLAC_Demo_Common.pas`, `Opus_demo\_Opus_Demo_Common.pas`.
- `Binary\` holds demo audio assets only (`.wav` / `.mp3` / `.aac` / `.flac` / `.opus` / `.zpk`); no `.exe`, `.log` or other build / run outputs are stored there.

## Screenshots

All 31 real demo UI screenshots (JPG, quality 50) are shown directly at the end of the root README, grouped by Delphi / Lazarus and by feature, with a one-line purpose caption above every image:

- Chinese README: [../README.md — 全部 Demo 界面截图](../README.md#全部-demo-界面截图)
- English README: [../README_en.md — All demo screenshots](../README_en.md#all-demo-screenshots)

The source image files live under `demos/screenshots/` and correspond one-to-one with the demo list above.

## Generate and build with Pascal Make

Generated `.lpi` / `.dproj` files are committed; regenerate them with `pmmake` when needed:

```bat
:: regenerate the 20 .lpi + 11 .dproj files only (no build)
pmmake demos\pmmake.pms

:: generate and compile all 31 projects (Release; compile only, no run tests)
set DCC_UnitSearchPath=<repo>\src;<repo>\demos\delphi\MP3_Demo
pmmake demos\pmmake.pms --build --mode=Release
```

- **Lazarus**: the `unitpath` in `pmmake.pms` lists `..\src` and the five shared-helper folders; pmmake converts them to relative `OtherUnitFiles` paths in each `.lpi`. Outputs go to `demos\bin\lazarus`, intermediates to `demos\build\lazarus\<project>`.
- **Delphi**: `emitpaths = off` keeps `.dproj` free of unit search paths. Before building, add `<repo>\src` and `<repo>\demos\delphi\MP3_Demo` to the Delphi global Library path, or provide them through `DCC_UnitSearchPath` (absolute paths recommended). Outputs go to `demos\bin\delphi`, DCUs to `demos\build\delphi\<project>`.
- `.gitignore` excludes `demos\bin`, `demos\build`, `demos\Temp` and compiler intermediates; run full build checks in a local copy or temp directory to keep the repository clean.

## Opening a single project in the IDE

- Lazarus: open `demos\lazarus\<group>\<project>\<project>.lpi`.
- Delphi: open `demos\delphi\<group>\<project>\<project>.dproj` (with the global Library path or `DCC_UnitSearchPath` configured first).

## Verification record

Completed on 2026-12-20 on Windows x64 (AIBASE1):

1. `pmmake demos\pmmake.pms` generated 31 projects (20 LPI + 11 DPROJ, 0 failed).
2. Baseline compile before the `PRP` rename: **31/31 passed**.
3. `PRP` renamed the 193 library units / includes from `Z.*` to `MA.*` and updated demo `unit`, `uses` and `{$I}` references; `pmmake demos\pmmake.pms` was then run again to regenerate the projects.
4. Post-rename compile: **31/31 passed** (FPC 3.2.2 / Lazarus 4.8; Delphi 13 / Studio 37.0 Win64).
5. As requested, these were **compile tests only; demos were not run**.

Note: the original Delphi MP3 demo forms called the older API names `MP3ProbeWavSize` / `MP3ReadWav` / `MP3ProbeMp3`; they were aligned with the current library and the original Lazarus MP3 demos and renamed in this repository to `MP3ProbeWavSizeFile` / `MP3ReadWavFile` / `MP3ProbeMp3File`.