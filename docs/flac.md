# Z.FLAC

Native FLAC encoder and decoder written in pure Object Pascal. The library has
no external dependencies, compiles with Free Pascal 3.2.2 and Delphi 37.0, and
ships with a WAV / PCM stream facade in `Z.FLAC.pas`.

## Units

- **`Z.FLAC.Types.pas`** — Shared constants, FLAC error codes, sample buffers, `TFLACStreamInfo`, `TFLACMetadata`, MD5 digest helpers.
- **`Z.FLAC.CRC.pas`** — FLAC CRC-8 (frame header) and CRC-16 (frame footer) tables and helpers.
- **`Z.FLAC.BitIO.pas`** — MSB-first bit reader and bit writer used by frames, residuals and metadata.
- **`Z.FLAC.MD5.pas`** — MD5 context and digest calculation for PCM integrity.
- **`Z.FLAC.Metadata.pas`** — Metadata block header parsing and writing, `STREAMINFO`, `VORBIS_COMMENT`, and STREAMINFO back-patching for seekable streams.
- **`Z.FLAC.Decoder.pas`** — Native FLAC frame decoder: fixed and variable block sizes, CONSTANT / VERBATIM / FIXED / LPC subframes, Rice / Rice2 / escape residuals, CRC checks, channel decorrelation.
- **`Z.FLAC.Encoder.pas`** — Native FLAC encoder: fixed block sizes, CONSTANT / VERBATIM / FIXED / LPC subframes, four stereo decorrelation modes, Rice / escape residual coding, STREAMINFO placeholder patched at the end.
- **`Z.FLAC.pas`** — High-level facade: WAV probing and read/write (8/16/24/32-bit PCM, plain or `WAVE_FORMAT_EXTENSIBLE`), file and memory-stream encode/decode, STREAMINFO probing.

## Public facade

The main entry unit is `Z.FLAC`. Callers that use its record types directly
should also list `Z.FLAC.Types` in their `uses` clause.

```pascal
options := FLACDefaultEncodeOptions;   // level 5, block size 0 -> default 4096
options.CompressionLevel := 5;
FLACEncodeWavFileEx('input.wav', 'output.flac', options, err);
FLACProbeFlacFile('output.flac', streamInfo, err);
FLACDecodeToWavFile('output.flac', 'back.wav', err);
```

Available functions:

- `FLACDefaultEncodeOptions`
- `TCore_Stream` primary API: `FLACProbeWavStream`, `FLACReadWavStream`,
  `FLACWriteWavStream`, `FLACEncodeWavStream`, `FLACEncodeWavStreamEx`,
  `FLACEncodePcmStream`, `FLACProbeFlacStream`, `FLACDecodeStreamToPcm`,
  `FLACDecodeStreamToWav`
- File helpers (thin `TCore_FileStream` wrappers that call the stream API):
  `FLACProbeWavFile`, `FLACReadWavFile`, `FLACWriteWavFile`,
  `FLACEncodeWavFile`, `FLACEncodeWavFileEx`, `FLACDecodeFileToPcm`,
  `FLACProbeFlacFile`, `FLACDecodeToWavFile`
- `Z.FLAC.Metadata`: `FLACReadMetadata`, `FLACWriteMetadata`,
  `FLACRewriteStreamInfo`, `FLACProbeStream`, `FLACProbeFile`

Output streams are rewound and truncated (`Position := 0; Size := 0`) before
writing, so reused memory streams never keep stale trailing bytes.

All integer samples in the facade are sign-extended into `Int32`; metadata in
`TFLACStreamInfo` and `TFLACWavInfo` carries the real channel and bit counts.

## Encoder notes

- Default block size is 4096; explicit block sizes are accepted through
  `TFLACEncodeOptions.BlockSize`.
- Compression levels 0..8 select the maximum LPC order and Rice partition order:
  0: 0 / 0, 1: 0 / 2, 2: 4 / 3, 3: 6 / 4, 4: 8 / 5, 5: 12 / 6, 6: 16 / 6,
  7: 24 / 7, 8: 32 / 8.
- LPC analysis uses windowed autocorrelation (Tukey 0.5 and Hann are both tried
  per order) followed by Levinson-Durbin, then chooses by the real encoded
  residual bit cost. The windowing fixed ill-conditioned autocorrelation on
  near-pure tones and improved compression substantially on test tones.
- Residuals use Rice / escape partitioning; stereo uses the standard four
  channel assignments (independent, left/side, right/side, mid/side).
- MD5 is computed over little-endian signed PCM at the stream bit depth and
  written back into STREAMINFO.

## Compatibility scope

- Facade WAV input/output: 8, 16, 24 and 32-bit PCM, mono through multichannel,
  plain PCM and `WAVE_FORMAT_EXTENSIBLE`.
- Decoder: verified against external reference streams including 1/2/3/6/8
  channels and 8/16/24/32-bit samples.
- Encoder: fixed block sizes; writes STREAMINFO and optional VORBIS_COMMENT.
  Other metadata blocks (PADDING, APPLICATION, SEEKTABLE, CUESHEET, PICTURE)
  are recognized by the metadata parser but the encoder does not generate
  SEEKTABLE / CUESHEET / PICTURE blocks.

## Building

No compiler search path is hard-coded in source files. Add the directory
containing these units to the compiler unit path.

Free Pascal (example for Windows x86_64, output under a temporary build folder):

```text
fpc -Mdelphi -FuX:\flac -FU<unit-output-dir> -o<exe-dir>\test.exe test.dpr
```

Delphi (example for Win64; global library paths or `-I`/`-U` are supplied on
the command line by the caller):

```text
dcc64 -B -NS<delphi-rtl-units> "-UX:\flac;<delphi-lib-units>" -IX:\flac -NU<unit-output-dir> -E<exe-dir> test.dpr
```

Library units are designed for both FPC (`{$MODE DELPHI}`) and Delphi; use
Windows CRLF line endings in source files.

## Verification evidence

The library was exercised with a standalone self-test (`259` checks covering
bit I/O, CRC, MD5, metadata, WAV facade, round trips across bit depths and
channel counts, encoder levels and error paths) plus external cross-checks.

- **FPC 3.2.2, Windows x86_64** — Result: 259 checks, 0 failed; Notes: Full self-test, all passed; about 20 s after adding LPC windowing.
- **Delphi 37.0 `dcc64`, Windows x64** — Result: 259 checks, 0 failed; Notes: Full self-test, about 12.5 s.
- **Delphi 37.0 `dcc32`, Windows x86** — Result: 259 checks, 0 failed; Notes: Full self-test, about 24.5 s.
- **FPC 3.2.2, Debian 13 Linux x86_64** — Result: 259 checks, 0 failed; Notes: Full self-test, about 14 s; 43/43 reference FLAC decode.
- **FPC 3.2.2, Linux aarch64 (cross `ppca64`, run under `qemu-aarch64`)** — Result: 259 checks, 0 failed; Notes: Full self-test, about 1 min 47 s; 43/43 reference FLAC decode.
- **Delphi 37.0 `dccarm64ec`** — Result: Compiled and linked; Notes: WinARM64EC executable produced; not executed on this x64 host.
- **Delphi 37.0 `dcclinux64`** — Result: Units + test object compiled; Notes: Link stopped: Linux SDK not installed on this host (undefined `memset`/`mmap`...). Not executed.
- **Delphi 37.0 `dccosxarm64`** — Result: Units + test object compiled; Notes: Link stopped: Apple SDK missing; not executed.
- **Delphi 37.0 `dccaarm64`** — Result: Units + test object compiled; Notes: Link stopped: Android linker `ldandroid.exe` missing; not executed.
- **FPC 3.2.2, Windows i386** — Result: Not built locally; Notes: No `ppc386`/i386 FPC compiler installed on this host; x86 runtime evidence comes from Delphi `dcc32`.

### External interoperability

- `flac.exe` 1.5.0 matrix: 133/133 passed. Each case encoded with Z.FLAC,
  verified by `flac -t`, decoded by `flac -d` and compared byte-for-byte with
  the source PCM; Z.FLAC decode-to-WAV output was also compared byte-for-byte.
- FFmpeg 9.0.2 independent decoder cross-check: 117/117 passed. 13 bit-depth /
  channel combinations (8/16/24/32-bit x 1/2/3/6/8 channels), 3 waveform kinds
  and levels 0/5/8 were encoded by Z.FLAC and decoded by FFmpeg to `s32le`,
  with every sample compared against the source WAV shifted to 32-bit.
- 43 reference FLAC files generated by `flac.exe` / FFmpeg (including 6/8
  channels and 24/32-bit) were decoded successfully on FPC Windows x64, FPC
  Debian Linux x64 and FPC Linux arm64 under qemu-user (43/43 each).

### Compression examples

Measured on generated stereo 16-bit test tones; lower is smaller:

- **20,000-frame 440 Hz stereo 16-bit tone** — Reference `flac -5`: 15,493; Reference `flac -8`: 11,821; Z.FLAC L5: 11,218; Z.FLAC L8: 11,047
- **2 s multi-tone stereo 16-bit tone** — Reference `flac -5`: 8,074; Reference `flac -8`: 7,717; Z.FLAC L5: 6,612; Z.FLAC L8: 6,181

### Demos

Lazarus + FPC UI demos using this library (with a relative copy under
`<demos>\flac_demo\lib\flac`) are in `<demos>\flac_demo`:

- `_990_FLAC_HelloWorld` - one-button encode / decode round trip.
- `_991_FLAC_Encode` - encode with selectable level and block size.
- `_992_FLAC_Decode` - header analysis, decode to WAV, MD5 and source check.
- `_993_FLAC_LevelLab` - levels 0..8 sweep with round-trip verification.

Each demo writes startup and exit files next to its executable using the exe
name as prefix, and keeps all source files in its own folder.