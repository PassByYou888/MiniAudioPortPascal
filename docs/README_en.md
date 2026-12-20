# Documentation index

> Chinese version: [README.md](README.md) | English version: [README_en.md](README_en.md) | Repository overview: [../README_en.md](../README_en.md) | Demos & screenshots: [../demos/README_en.md](../demos/README_en.md) | LLM index: [../llms.txt](../llms.txt)

This folder keeps the original technical notes from the source audio libraries unchanged (they still use the original `Z.*` unit names and source drive-path wording). In this repository every `Z.*` unit and include maps to `MA.*`, for example `Z.MiniAudio.Engine.pas` → `src\MA.MiniAudio.Engine.pas` and `Z.MP3.pas` → `src\MA.MP3.pas`.

| File | Contents |
| --- | --- |
| [`miniaudio.md`](miniaudio.md) | MiniAudio Pascal port overview: API, unit list, build matrix, tests and limits |
| [`miniaudio-coverage.md`](miniaudio-coverage.md) | MiniAudio feature coverage and uncovered items |
| [`miniaudio-platforms.md`](miniaudio-platforms.md) | Platform backend linking details and notes |
| [`mp3.md`](mp3.md) | MP3 codec technical notes (`MA.MP3.*`) |
| [`aac.md`](aac.md) | AAC codec technical notes (`MA.AAC.*`) |
| [`flac.md`](flac.md) | FLAC codec technical notes (`MA.FLAC.*`) |
| [`opus.md`](opus.md) | Opus codec technical notes (`MA.Opus.*`) |

For demo projects and build steps, see [`../demos/README_en.md`](../demos/README_en.md); for the 31 UI screenshots, see the end of the root [`../README_en.md`](../README_en.md#all-demo-screenshots); for the overview, see [`../README_en.md`](../README_en.md); for the LLM-oriented repository index, see [`../llms.txt`](../llms.txt).