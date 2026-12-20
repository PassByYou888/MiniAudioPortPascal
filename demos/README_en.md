# MiniAudioPortPascal demos

> Chinese version: [README.md](README.md) | English version: [README_en.md](README_en.md) | Repository overview: [../README_en.md](../README_en.md) | Technical notes: [../docs/README_en.md](../docs/README_en.md) | LLM index: [../llms.txt](../llms.txt)

This folder contains 31 GUI demos: 11 Delphi/VCL (5 MiniAudio + 6 MP3) and 20 Lazarus/LCL (5 MiniAudio + 6 MP3 + 4 AAC + 4 FLAC + 1 Opus). Sources were collected from the matching demos in the original Delphi and Lazarus demo sets, migrated to the `MA.*` units, and their `.lpi` / `.dproj` files are generated and maintained by `demos\pmmake.pms`.

`demos/screenshots/` contains 31 matching UI screenshots (Delphi screenshots from the original Delphi demo set, Lazarus screenshots from the original Lazarus demo set), embedded below by group. UI titles and log text in the screenshots keep the original demo `Z.*` wording; they show the same demos before the unit namespace was renamed to `MA.*`.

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

### Delphi · MiniAudio_Demo (5)

| `_950_MiniAudioDemoCenter` | `_951_MiniAudioHello` |
| --- | --- |
| ![Delphi _950_MiniAudioDemoCenter](screenshots/delphi/MiniAudio_Demo/_950_MiniAudioDemoCenter_screen.png) | ![Delphi _951_MiniAudioHello](screenshots/delphi/MiniAudio_Demo/_951_MiniAudioHello_screen.png) |
| **`_952_MiniAudioPlayer`** | **`_953_MiniAudioSynth`** |
| ![Delphi _952_MiniAudioPlayer](screenshots/delphi/MiniAudio_Demo/_952_MiniAudioPlayer_screen.png) | ![Delphi _953_MiniAudioSynth](screenshots/delphi/MiniAudio_Demo/_953_MiniAudioSynth_screen.png) |
| **`_954_MiniAudioSpatial`** | |
| ![Delphi _954_MiniAudioSpatial](screenshots/delphi/MiniAudio_Demo/_954_MiniAudioSpatial_screen.png) | |

### Delphi · MP3_Demo (6)

| `_990_MP3_HelloWorld` | `_991_MP3_Encode` |
| --- | --- |
| ![Delphi _990_MP3_HelloWorld](screenshots/delphi/MP3_Demo/_990_MP3_HelloWorld_screen.png) | ![Delphi _991_MP3_Encode](screenshots/delphi/MP3_Demo/_991_MP3_Encode_screen.png) |
| **`_992_MP3_Decode`** | **`_993_MP3_Batch`** |
| ![Delphi _992_MP3_Decode](screenshots/delphi/MP3_Demo/_992_MP3_Decode_screen.png) | ![Delphi _993_MP3_Batch](screenshots/delphi/MP3_Demo/_993_MP3_Batch_screen.png) |
| **`_994_MP3_SimdLab`** | **`_995_MP3_BitrateCurve`** |
| ![Delphi _994_MP3_SimdLab](screenshots/delphi/MP3_Demo/_994_MP3_SimdLab_screen.png) | ![Delphi _995_MP3_BitrateCurve](screenshots/delphi/MP3_Demo/_995_MP3_BitrateCurve_screen.png) |

### Lazarus · MiniAudio_Demo (5)

| `_950_MiniAudioDemoCenter` | `_951_MiniAudioHello` |
| --- | --- |
| ![Lazarus _950_MiniAudioDemoCenter](screenshots/lazarus/MiniAudio_Demo/_950_MiniAudioDemoCenter_screen.png) | ![Lazarus _951_MiniAudioHello](screenshots/lazarus/MiniAudio_Demo/_951_MiniAudioHello_screen.png) |
| **`_952_MiniAudioPlayer`** | **`_953_MiniAudioSynth`** |
| ![Lazarus _952_MiniAudioPlayer](screenshots/lazarus/MiniAudio_Demo/_952_MiniAudioPlayer_screen.png) | ![Lazarus _953_MiniAudioSynth](screenshots/lazarus/MiniAudio_Demo/_953_MiniAudioSynth_screen.png) |
| **`_954_MiniAudioSpatial`** | |
| ![Lazarus _954_MiniAudioSpatial](screenshots/lazarus/MiniAudio_Demo/_954_MiniAudioSpatial_screen.png) | |

### Lazarus · MP3_Demo (6)

| `_990_MP3_HelloWorld` | `_991_MP3_Encode` |
| --- | --- |
| ![Lazarus _990_MP3_HelloWorld](screenshots/lazarus/MP3_Demo/_990_MP3_HelloWorld_screen.png) | ![Lazarus _991_MP3_Encode](screenshots/lazarus/MP3_Demo/_991_MP3_Encode_screen.png) |
| **`_992_MP3_Decode`** | **`_993_MP3_Batch`** |
| ![Lazarus _992_MP3_Decode](screenshots/lazarus/MP3_Demo/_992_MP3_Decode_screen.png) | ![Lazarus _993_MP3_Batch](screenshots/lazarus/MP3_Demo/_993_MP3_Batch_screen.png) |
| **`_994_MP3_SimdLab`** | **`_995_MP3_BitrateCurve`** |
| ![Lazarus _994_MP3_SimdLab](screenshots/lazarus/MP3_Demo/_994_MP3_SimdLab_screen.png) | ![Lazarus _995_MP3_BitrateCurve](screenshots/lazarus/MP3_Demo/_995_MP3_BitrateCurve_screen.png) |

### Lazarus · aac_demo (4)

| `_996_AAC_HelloWorld` | `_997_AAC_Encode` |
| --- | --- |
| ![Lazarus _996_AAC_HelloWorld](screenshots/lazarus/aac_demo/_996_AAC_HelloWorld_screen.png) | ![Lazarus _997_AAC_Encode](screenshots/lazarus/aac_demo/_997_AAC_Encode_screen.png) |
| **`_998_AAC_Decode`** | **`_999_AAC_Probe`** |
| ![Lazarus _998_AAC_Decode](screenshots/lazarus/aac_demo/_998_AAC_Decode_screen.png) | ![Lazarus _999_AAC_Probe](screenshots/lazarus/aac_demo/_999_AAC_Probe_screen.png) |

### Lazarus · flac_demo (4)

| `_990_FLAC_HelloWorld` | `_991_FLAC_Encode` |
| --- | --- |
| ![Lazarus _990_FLAC_HelloWorld](screenshots/lazarus/flac_demo/_990_FLAC_HelloWorld_screen.png) | ![Lazarus _991_FLAC_Encode](screenshots/lazarus/flac_demo/_991_FLAC_Encode_screen.png) |
| **`_992_FLAC_Decode`** | **`_993_FLAC_LevelLab`** |
| ![Lazarus _992_FLAC_Decode](screenshots/lazarus/flac_demo/_992_FLAC_Decode_screen.png) | ![Lazarus _993_FLAC_LevelLab](screenshots/lazarus/flac_demo/_993_FLAC_LevelLab_screen.png) |

### Lazarus · Opus_demo (1)

| `_990_Opus_Studio` |
| --- |
| ![Lazarus _990_Opus_Studio](screenshots/lazarus/Opus_demo/_990_Opus_Studio_screen.png) |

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