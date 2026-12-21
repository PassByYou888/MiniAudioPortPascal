# Z.Opus - pure Pascal Opus (CELT) codec + Ogg Opus container

Z.Opus is a pure Object Pascal implementation of the Opus audio codec's CELT
layer plus the standard Ogg Opus container (RFC 7845), written in the style of
the Z libraries and compiled with both Free Pascal 3.2.2 (Delphi mode) and
Delphi 13.

## What is implemented

- Fixed 48 kHz CELT mode, 21 bands, 120/240/480/960 samples per frame
  (2.5 / 5 / 10 / 20 ms), mono and stereo.
- All five Opus bandwidth configurations exposed by CELT: narrowband,
  mediumband, wideband, superwideband and fullband (configs 16..31).
- Range encoder/decoder (entenc/entdec equivalent), energy prediction and
  coarse/fine quantisation, TF/spread/anti-collapse, dynalloc, allocation,
  PVQ band coding, MDCT/FFT, pitch postfilter and overlap-add synthesis.
- `Z.Opus.pas` facade: `TOpusEncoder`, `TOpusDecoder`,
  `OpusPacketParse`, `OpusSamplesPerFrame`, WAV and raw float helpers, with
  `TCore_Stream` as the primary API and explicit `*File` wrappers.
- `Z.Opus.Ogg.pas`: standard **Ogg Opus** (`.opus`) reading and writing:
  - Ogg page framing, lacing tables, packet continuation across pages, BOS/EOS
    flags, CRC-32 (polynomial `0x04C11DB7`, MSB-first, initial 0).
  - `OpusHead` (version 1, mono/stereo mapping family 0, input sample rate,
    pre-skip, output gain) and `OpusTags` (vendor and UTF-8 comments).
  - Granule positions, pre-skip trimming and EOS end trimming.
  - `TOpusOggWriter` / `TOpusOggReader` classes working directly on `TCore_Stream`.
  - Convenience APIs: `OggOpusEncodeStream`, `OggOpusDecodeStream`,
    `SaveOggOpusFile`, `LoadOggOpusFile`, `DecodeOggOpusToWavStream` and
    `DecodeOggOpusToWavFile`.
- `TCore_Stream` helpers in `Z.Opus.pas`: `LoadWavStream`,
  `SaveWavPcm16Stream`, `LoadRawF32Stream`, `SaveRawF32Stream`; the
  `LoadWavFile`, `SaveWavPcm16File`, `LoadRawF32File`, `SaveRawF32File` file
  helpers are thin `TCore_FileStream` wrappers over the stream versions.

## What is intentionally not implemented

- SILK and hybrid Opus modes (TOC configs 0..15). The high-level decoder
  reports `OPUS_UNIMPLEMENTED` for such packets; the encoder emits CELT-only
  packets only. An Ogg Opus file carrying SILK/hybrid still parses as Ogg and
  reports `OPUS_UNIMPLEMENTED` when decoded.
- Ogg Opus mapping family 1+ (multichannel) and more than two channels are
  rejected; only mono/stereo mapping family 0 is supported by the codec and
  writer. The writer emits a fixed single logical stream and fixed vendor tag
  (the reader accepts arbitrary vendor/comments and ignores pages from other
  multiplexed serials).
- Ogg Opus streams are read sequentially from the current `TCore_Stream` position;
  random seeking, chained-stream playback and multiplexing multiple Opus
  streams are not provided. Ogg Opus comment writing beyond the fixed vendor
  string is not exposed by the writer.
- The encoder is a simplified fixed long-block encoder: no transient detector,
  no pitch postfilter, fixed spreading and allocation trim. Bit-exact
  alignment with libopus's encoder is therefore not a goal; the decoder is
  compared sample-by-sample against libopus 1.5.2. Packet loss concealment is
  a simplified comfort-noise generator rather than libopus's full PLC.
- `opus_encode_float`'s 3 Hz DC rejection prefilter is not applied by the
  facade; callers can apply their own high-pass if needed.

## Ogg Opus details

- Default pre-skip is 120 samples (`OPUS_OGG_DEFAULT_PRE_SKIP`), matching the
  CELT encoder look-ahead measured and verified by the round-trip tests.
  `OggOpusEncodeStream` / `SaveOggOpusFile` pad the final frame so pre-skip
  does not shorten the output, and set the final granule to
  `PreSkip + inputFrames`; the reader skips pre-skip and trims the last packet
  to the EOS granule.
- The writer splits packets into Ogg lacing segments (255-byte segments plus a
  final `<255` segment, including a zero terminator when the length is a
  multiple of 255) and starts a new page before exceeding 255 segments.
- `TOpusOggReader.DecodeNextPacket` returns samples per channel, 0 at clean
  end of stream, or a negative `OPUS_*` error. `DecodeAll` collects the whole
  stream into one interleaved float buffer. Bad CRC, malformed pages, missing
  continuation and unsupported headers set `LastError` to
  `OPUS_INVALID_PACKET` (or the decoder error).

## Validation performed

Reference: libopus 1.5.2 built in float mode on Windows x64, and ffmpeg 9.0.2.

- Core decoder matrix vs libopus on 15 streams covering mono/stereo, all four
  frame sizes, 32..128 kbps and forced NB/MB/WB/SWB/FB bandwidths:
  SNR 135.9..150.8 dB, max absolute difference <= 3.5e-7.
- Encoder streams decode in both libopus and this decoder with cross-decoder
  SNR 135.7..138.7 dB (max difference <= 3e-7); decoded RMS tracks input RMS.
- Ogg Opus + TCore_Stream suite (same source compiled with FPC Win64, FPC Linux x64
  and Delphi 13 Win64): **31 PASS / 0 FAIL** on each run:
  - Mono 2.5/5/10/20 ms and stereo 5/10/20 ms stream round trips with
    48,123-frame non-multiple inputs; exact output frame count and SNR
    20.2..31.4 dB.
  - File round trips (`SaveOggOpusFile` / `LoadOggOpusFile`) for mono and
    stereo 20 ms; WAV PCM16 and raw float `TCore_Stream` round trips with exact
    payload sizes; corrupted-CRC rejection.
  - Decoding an ffmpeg/libopus CELT Ogg Opus reference file: 48,000 frames x
    2 ch, vendor `Lavf63.1.102`, header/pre-skip parsed correctly. Comparing
    our decoded PCM with ffmpeg's decode gives SNR 140.19 dB and max
    difference 2.98e-8.
  - Our generated `.opus` files decode in ffmpeg with exact frame counts
    (48,123 frames, mono at 96 kbps and stereo at 128 kbps) and matching quality
    (stereo 128 kbps test signal SNR 20.23 dB vs source, identical to our own round trip).
  - Delphi 13 dcc32 (Win32), dcc64 (Win64), dcclinux64 (Linux x64) and
    dccarm64ec (Windows ARM64EC) all compile `Z.Opus.Ogg.pas` and all library
    units; the Delphi Win64 console test also runs 31/31 PASS.
- Demo `<demos>\Opus_demo`: `--selftest` PASS including the `.opus` round trip
  (48,000 frames x 2 ch, Ogg SNR 14.72 dB, raw path SNR 14.89 dB); `--sweep`
  covers 40 configurations with **38 PASS / 0 FAIL / 2 SKIP** (stereo 2.5 ms
  at 32/48 kbps documented as below its usable rate).
- Compiler coverage verified: FPC 3.2.2 x86_64-win64 (local) and x86_64-linux
  (Debian 13.5 remote host); Delphi 13 Win32/Win64/Linux x64/ARM64EC compile
  checks, plus Delphi Win64 runtime test.
- Not yet run: FPC i386 and ARM64 targets (no FPC i386/ARM64 compiler was
  installed on the build or remote hosts); Delphi binaries were compile-checked
  on non-Windows targets but not executed there.

## Files

- `Z.Opus.Types.pas` : shared types, constants, numeric helpers
- `Z.Opus.EntCode.pas` : range coder
- `Z.Opus.Tables.pas`, `Z.Opus.ModeData.inc`, `Z.Opus.BandData.inc`,
  `Z.Opus.QuantData.inc`, `Z.Opus.RateData.inc`, `Z.Opus.CwrsData.inc`,
  `Z.Opus.BandsData.inc` : static CELT tables and mode data
- `Z.Opus.FFT.pas`, `Z.Opus.Mdct.pas` : FFT and MDCT
- `Z.Opus.VQ.pas` : PVQ search and indexing
- `Z.Opus.QuantBands.pas` : energy / band coding
- `Z.Opus.Bands.pas` : band quantisation and synthesis helpers
- `Z.Opus.Rate.pas` : bit allocation
- `Z.Opus.CeltDecoder.pas`, `Z.Opus.CeltEncoder.pas` : CELT core
- `Z.Opus.pas` : public facade, WAV/raw `TCore_Stream` helpers and `*File` wrappers
- `Z.Opus.Ogg.pas` : Ogg Opus container, `OpusHead`/`OpusTags`, CRC-32,
  granule/pre-skip handling and `TCore_Stream` reader/writer classes

## Documentation note

All source files use CRLF line endings. The layout intentionally mirrors
`<core-lib>\mp3`: plain units with no Windows-only dependencies, ready to be compiled
by FPC or Delphi.