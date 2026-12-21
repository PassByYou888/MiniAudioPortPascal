# Z.MiniAudio

Pascal port of [miniaudio](https://github.com/mackron/miniaudio) 0.11.26, focused on a
clean Delphi/Lazarus compatible API rather than a line-by-line transliteration of the
83k-line single header.

All source comments are English. The base DSP/device units remain independent of
the Z library (except the optional `Z.Define.inc`); the integrated audio codec
adapters (`Z.MiniAudio.Flac`, `Z.MiniAudio.Mp3`, `Z.MiniAudio.AAC`,
`Z.MiniAudio.Opus`) are strong-dependency bridges over the native Pascal codec
libraries in `<core-lib>\flac`, `<core-lib>\mp3`, `<core-lib>\aac` and `<core-lib>\opus`, and use `Z.Core`
streams (`TCore_Stream`) as their primary I/O contract. In `<core-lib>\MediaKit`, only
`Z.MediaKit.Player.pas` consumes these adapters; the container codec, encoder
and standalone FLAC backend keep direct dependencies on the codec libraries.

## Units

- **`Z.MiniAudio.Types.pas`** — Base types, `ma_result` codes (every value identical to `miniaudio.h` 0.11.26) plus `ma_result_description` with the upstream wording, formats, device/config records, helpers
- **`Z.MiniAudio.Utils.pas`** — Logger, allocator bridge (`ma_malloc/free`), clock, sleep, dither, `ma_calculate_frame_count_after_resampling`
- **`Z.MiniAudio.Convert.pas`** — Sample format conversion, channel mixing, streaming linear resampler (`TmaDataConverter`)
- **`Z.MiniAudio.RingBuffer.pas`** — Lock protected PCM ring buffer (`TmaPcmRingBuffer`, with `SeekWrite` for `ma_pcm_rb_seek_write`) and the duplex capture ring `TmaDuplexRingBuffer` (`ma_duplex_rb`: sized for five internal periods, write cursor pre-advanced by two)
- **`Z.MiniAudio.DataSource.pas`** — `TmaDataSource`, `TmaAudioBuffer`
- **`Z.MiniAudio.PcmSource.pas`** — `TmaPcmSource`: the contract every container reader implements
- **`Z.MiniAudio.Wav.pas`** — WAV reader/writer: PCM 8/16/24/32, IEEE float, A-law, mu-law
- **`Z.MiniAudio.Flac.pas`** — FLAC bridge over `<core-lib>\flac`: `TFlacReader` (stream to f32), `TmaFlacEncoder` (streaming encoder), STREAMINFO/metadata/codec-private builders, CRC/MD5/totals/continuity frame scanning (`ma_flac_scan_stream`) and stream-to-PCM decode helpers
- **`Z.MiniAudio.AAC.pas`** — AAC bridge over `<core-lib>\aac`: `TmaAacReader` (ADTS/M4A stream to f32), `TmaAacEncoder`, ADTS header/ASC builders and stream decode/encode helpers
- **`Z.MiniAudio.Opus.pas`** — Opus bridge over `<core-lib>\opus`: `TmaOpusDecoder`, per-frame and Ogg Opus encoders (`TmaOpusEncoder`, `TmaOpusOggEncoder`), `TmaOpusReader`, `OpusHead` parse/build and packet duration helpers
- **`Z.MiniAudio.Mp3.pas`** — MP3 decoder (minimp3 port): MPEG-1/2/2.5 Layer I/II/III, joint stereo, bit reservoir, Xing/Info + LAME gapless, `TMp3Reader` for the facade; also the encoder/stream bridge over `<core-lib>\mp3` (`TmaMp3Encoder`, frame/header parsing helpers)
- **`Z.MiniAudio.Mp3.Tables.inc`** — Huffman/scalefactor/window tables, extracted from `miniaudio.h` by `test/smoke_mp3/gen_tables.py`
- **`Z.MiniAudio.Decoder.pas`** — `TmaDecoder` facade (file/memory/`TCore_Stream`), WAV/FLAC/Opus/AAC/MP3 detection by content, format/rate conversion, seek
- **`Z.MiniAudio.Encoder.pas`** — `TmaEncoder` facade (`TCore_Stream`): WAV, FLAC, AAC, MP3 and Opus encoding with codec tuning fields in `ma_encoder_config`
- **`Z.MiniAudio.ResourceManager.pas`** — `TmaResourceManager`: decoded PCM cache (one decode per file, reference counted `TmaResourceSource` handing out the cached frames without a copy) plus the encoded byte cache (`LoadEncoded`/`IsEncodedOnly`/`GetEncodedBytes` keeps the file exactly as it is on disk, `CreateDecoderSource` opens a `TmaResourceDecoderSource` that decodes a fresh stream from those bytes on every open, with loop and seek), synchronous `Load` plus a background loader thread for `LoadAsync`/`WaitFor` with a priority ordered request queue and an `OnLoadComplete` callback, `MaxCachedEntries` eviction by last use, hit/miss and byte/frame statistics that count both caches
- **`Z.MiniAudio.Generation.pas`** — Signal generators: `ma_waveform` (sine/square/triangle/sawtooth), `ma_pulsewave` (square with duty cycle), `ma_noise` (white/pink/brownian), all as `TmaDataSource`
- **`Z.MiniAudio.ChannelConverter.pas`** — `ma_channel_converter` port: the seven standard channel maps (microsoft/alsa/rfc3551/flac/vorbis/sound4/sndio, webaudio and default as aliases), the 52x6 plane ratio table behind the rectangular weights, the five conversion paths (passthrough / mono_out / mono_in / shuffle / weights), identical results for u8/s16/s24/s32/f32, the three mono expansion modes, custom weights and LFE synthesis from spatial channels
- **`Z.MiniAudio.DeviceIntf.pas`** — Contract between `TmaDevice` and the backends (breaks the unit cycle)
- **`Z.MiniAudio.Backend.Null.pas`** — Timing-accurate Null backend (regression baseline without hardware)
- **`Z.MiniAudio.Backend.WinMM.pas`** — Windows waveOut/waveIn backend (`winmm.dll`, own ABI records)
- **`Z.MiniAudio.Backend.WASAPI.pas`** — Windows WASAPI backend: shared mode, float32 mix format, event driven pump
- **`Z.MiniAudio.Backend.ALSA.pas`** — Linux ALSA backend (`asound.so.2`, `snd_pcm_*`)
- **`Z.MiniAudio.Backend.AAudio.pas`** — Android AAudio backend (`libaaudio.so`): builder configured playback/capture streams, low latency mode, default-only enumeration (links into a signed APK, no on-device run yet, API 26+)
- **`Z.MiniAudio.Backend.CoreAudio.pas`** — Apple backend: AudioUnit default output playback, HAL input capture, device enumeration (run on macOS 10.13 x86_64)
- **`Z.MiniAudio.Device.pas`** — `TmaContext`, `TmaDevice`, worker thread, callback pump; playback, capture and duplex (one callback carries both sides)
- **`Z.MiniAudio.Engine.pas`** — `TmaEngine`/`TmaSound`: mix bus with master volume and peak meter, per sound volume, linear fade and pitch (through the linear resampler), per sound channel mapping (`SetMixMode`/`SetChannelMapIn`, folded down with the channel converter when the source layout differs from the engine's), `PlaySoundFile` with optional native decode, offline `RenderPcmFrames`, a per sound effect chain (`CreateEffects`/`Effects`/`SourceNode`: the chunk is pushed through a `TmaNodeGraph` and pulled back, with effect tails rendered after the decoder ends), per sound spatialisation (`CreateSpatializer`/`SetPosition`, one master `TmaEngine.Listener` copied into every spatializer, `SetListenerPosition`/`SetListenerDirection`/`SyncListener`), `PlaySoundCached`/`PreloadSound` backed by the engine's own resource manager, `PlaySoundEncoded` for the encoded byte cache (the file is kept as it is on disk and each sound decodes its own stream from those bytes), and `TmaSoundGroup`: nestable buses with their own gain, fade, peak meter and sound count; optional `AutoRelease` parameter plus `TmaEngine.StopSound`/`ReleaseSound`/`IsSoundPlaying` give wrappers a lock-safe control handle (the `Z.Sound` adapter lives in `<core-lib>\Render\SoundInterfaceInMiniAudio`)
- **`Z.MiniAudio.NodeGraph.pas`** — Node graph and effects: `TmaNodeGraph`/`TmaNode` with input/output buses and pull memoisation, `TmaDataSourceNode`, `TmaPcmSourceNode` (push source used by the engine's per sound chains), splitter, channel combiner, `TmaBiquadNode` plus Butterworth `ma_lpf/ma_hpf` coefficient builders (order 1..8), `TmaDelayNode`, `TmaReverbNode` (Freeverb), `TmaSpatializerNode`, and the order 1..8 Butterworth cascades `TmaLpf`/`TmaHpf` with their `TmaLpfNode`/`TmaHpfNode`
- **`Z.MiniAudio.Filters.pas`** — The remaining filter families of miniaudio: `ma_lpf1`/`ma_hpf1` one pole sections, the second order `lpf2`/`hpf2`/`bpf2`/`notch2`/`peak2`/`loshelf2`/`hishelf2` with their `*__get_biquad_config` coefficient builders, the even order `ma_bpf` cascade (`order/2` sections, upstream Q 0.707107) and the matching nodes (`TmaLpf1Node`, `TmaHpf1Node`, `TmaBpfNode`, `TmaNotchNode`, `TmaPeakNode`, `TmaLowShelfNode`, `TmaHighShelfNode`)
- **`Z.MiniAudio.Resampler.pas`** — Resampling: `ma_linear_resampler` (config, `SetRate`/`SetRateRatio`, reset, process, input/output latency, required input and expected output frame counts) with the upstream f32 interpolation and timer bookkeeping, and the `TmaResampler` algorithm facade (linear implemented, speex/custom return `MA_NOT_IMPLEMENTED`)
- **`Z.MiniAudio.Spatializer.pas`** — Panner, listener and spatializer of miniaudio: `ma_vec3f` maths, stereo balance/pan, the three OpenAL attenuation models, cone and listener angular gain, per channel panning gains from the speaker directions, a smoothing gainer and the doppler ratio
- **`Z.MiniAudio.Gain.pas`** — `ma_gainer` (per channel gains plus master volume, linear ramp over `SmoothTimeInFrames`, the `$FFFFFFFF` "never set" sentinel so the first gain jumps instead of ramping, timer-only `Process(nil, nil, n)`) and `ma_fader` (linear fade between two volumes, `SetFade`/`SetFadeEx` with the negative cursor that delays the start, `GetCurrentVolume`; f32 only, otherwise `MA_NOT_IMPLEMENTED`). The SSE2 gainer path only changes dispatch, not arithmetic, so the scalar path is exact
- **`Z.MiniAudio.Vfs.pas`** — `ma_vfs` abstraction: `ma_open_mode_*`, the six virtual calls (`open/close/read/write/seek/tell` plus `info`), `TmaDefaultVfs` on `TFileStream`, the process wide `ma_vfs` and `ma_vfs_open_and_read_file` with the upstream `MA_DOES_NOT_EXIST`/`MA_AT_END`/`MA_TOO_BIG` branches
- **`Z.MiniAudio.Jobs.pas`** — The plumbing under the async loaders: `ma_slot_allocator` (32 slots per bitmap word, `MA_SLOT_ALLOCATOR_INVALID_SLOT` when full), `ma_fence` (acquire/release counter, wait returns `MA_TIMEOUT`), `ma_async_notification_poll`/`_event`, and `ma_job_queue` + `ma_device_job_thread` as `TmaJob`/`TmaJobQueue`/`TmaJobThread` (fixed capacity ring, own semaphore so the RTL signature differences do not leak, `Next` returns `MA_TIMEOUT` on an empty queue and `MA_CANCELLED` after `Quit`)
- **`Z.MiniAudio.PagedBuffer.pas`** — `ma_paged_audio_buffer`: append only page chain (`TmaPagedAudioBufferData` with a dummy head page and a published tail, `AllocatePage`/`AppendPage`/`AllocateAndAppendPage`, length by walking the list) and the reader `TmaPagedAudioBuffer`, a `TmaDataSource` that reads across page boundaries, returns `MA_AT_END`, seeks absolutely in both directions and refuses seeks past the end with `MA_BAD_SEEK`
- **`Z.MiniAudio.Pcm.pas`** — The procedural PCM helpers of the header that a class based port does not get for free: `ma_copy_pcm_frames`, `ma_silence_pcm_frames` (u8 silence is 128), `ma_offset_pcm_frames_ptr`/`_const_ptr`, `ma_clip_pcm_frames`, `ma_apply_volume_factor_pcm_frames` and its copying twin (8.8 fixed point plus arithmetic shift for integers, a plain multiply for f32), `ma_copy_and_apply_volume_factor_per_channel_f32`, `ma_mix_pcm_frames_f32` with saturation, `ma_blend_f32`, `ma_interleave_pcm_frames`/`ma_deinterleave_pcm_frames`, `ma_version_string` and `ma_log_level_to_string`
- **`Z.MiniAudio.pas`** — Compiles the whole library in one go; not a re-exporting umbrella (Delphi has no transitive `uses`)

Public naming follows miniaudio (`ma_device_init`, `ma_format_f32`, ...) so the C
documentation remains applicable. Enumerations are `Integer` + `MA_*` constants to keep
record layouts stable across compilers and bitnesses.

`TmaSound` objects are normally owned by the engine and freed by the mixer thread once
playback ends. Pass `AutoRelease = False` to `PlaySoundFile`/`PlaySoundCached`/
`PlaySoundEncoded`/`PlaySoundSource` (or clear `TmaSound.AutoRelease` before the sound
is exposed to the mixer) to keep the handle valid, then call `TmaEngine.ReleaseSound`
to stop and free it under the engine lock. `TmaEngine.StopSound` and
`TmaEngine.IsSoundPlaying` use the same lock. The optional parameter defaults to True,
so existing callers are unchanged. The `Z.Sound` backend built on these calls is
`<core-lib>\Render\SoundInterfaceInMiniAudio\Z.Sound.MiniAudio.pas`.

## Verified build matrix

`build/compile_matrix.ps1` compiles `Z.MiniAudio.pas` for every installed Delphi target.
Last run: **all PASS**.

- **Win32** — Compiler: dcc32; Result: PASS
- **Win64** — Compiler: dcc64; Result: PASS
- **Linux64** — Compiler: dcclinux64; Result: PASS
- **Android (ARM32)** — Compiler: dccaarm; Result: PASS
- **Android64** — Compiler: dccaarm64; Result: PASS
- **macOS x64** — Compiler: dccosx64; Result: PASS
- **macOS ARM64** — Compiler: dccosxarm64; Result: PASS
- **iOS simulator ARM64** — Compiler: dcciossimarm64; Result: PASS
- **iOS device ARM64** — Compiler: dcciosarm64; Result: PASS

FPC 3.2.2 / Lazarus 4.8 (Win64) also builds the library and the device smoke test; see
`test/smoke_fpc/smoke_device_fpc.lpi` (built with `lazbuild`).

Cross-checked by running, not just compiling: the 19 smoke tests built by
`dcclinux64` were copied to a Debian 13.7 machine and all passed, and the same 19
pass there when built by FPC 3.2.2, on FreeBSD 15.1 with FPC 3.2.3, and on a Mac
mini with macOS 10.13.6 / FPC 3.2.0. `PLATFORMS.md` lists the linker details
(`-O` library directory for Delphi Linux64, `-WM10.11` and `{$LINKFRAMEWORK}` for
FPC on Darwin, `cthreads` for FPC on Unix).

## Tests

Everything lives under `test/`, each test has its own output directory:

- `test/smoke_types` – types, allocator, clock, dither.
- `test/smoke_dsp` – format conversion round trips, resampling RMS, ring buffer wrap.
- `test/smoke_wav` – WAV encode/decode, seek, 24-bit, A-law, resampled decode.
- `test/smoke_flac` – FLAC decode against reference files: `make_data.py` (Python +
  libsndfile) writes `data/*.flac` plus the exact float32 samples, and the test compares
  them sample by sample (16/24-bit, mono/stereo, short and very quiet material) and
  checks seek. Verified under both Delphi and FPC.
- `test/smoke_mp3` – MP3 decode against reference files: `make_data.py` (Python +
  libsndfile/LAME for encoding, mpg123 for the reference decode) writes `data/*.mp3` plus
  the float32 reference, and the test compares nine vectors sample by sample after an
  alignment search: 16/24-bit sines, mono/stereo, 44.1/48 kHz, a very quiet tone, a
  100 Hz→8 kHz chirp, 8 kHz and 15 kHz tones, and broadband stereo/mono noise. It also
  covers the memory entry point, seek, and the `TmaDecoder` facade (content detection plus
  the converter path). `gen_tables.py` regenerates `Z.MiniAudio.Mp3.Tables.inc` from
  `_ref/miniaudio.h`. `run_tests.ps1` builds and runs the same program with FPC as well,
  which is what caught the FPC 3.2.2 `Single(Cardinal(a) shr b)` miscompilation noted in
  `Z.MiniAudio.Mp3.pas`.
- `test/smoke_device` – context/device lifecycle on the Null backend plus a real WinMM
  open/enumerate attempt; verifies start/stop/restart and callbacks.
- `test/smoke_wasapi` – WASAPI backend: endpoint enumeration, real shared-mode open,
  start/stop and callback flow; writes an unbuffered `smoke_wasapi.trace.log`.
- `test/smoke_engine` – engine mixing: two sounds through the Null backend, verifies the
  measured peak equals amplitude x volume, master volume mute, stopping a sound, automatic
  release of a finished sound, looping (position keeps growing and audio stays audible) and
  a linear fade out (peak drops to zero afterwards), and `TmaSoundGroup`: the group gain
  scales the sound, a nested group multiplies the gains (0.5 x 0.5), the parent fade
  silences the child, each group keeps its own peak meter and the tree releases finished
  sounds. Pitch: the same one second file renders 24000 frames at 2x, 48000 at unity and
  96000 at 0.5x (measured in rendered frames, because the Null backend is not real
  time), a pitch change mid play re-times the remainder, a looping pitched sound keeps
  looping, and a non positive pitch is ignored. Also built and run with FPC.
- `test/smoke_nodegraph` – node graph and effects, all checks numeric and hardware
  free: routing and bus volumes, the pull memoisation (one source split in two and
  recombined gives identical channels), the biquad cascade against the analytic
  Butterworth magnitude (orders 1..8 must be -3 dB at the cutoff, the stopband must
  roll off), delay semantics against `ma_delay_process_pcm_frames` (echo and
  feedback cases), the Freeverb tail (decays, stays bounded, dry-only is a wire),
  a decoded MP3 through the graph compared bit exactly against a direct decode,
  looping (no gap at the loop point, second pass equals the first), and the
  `TmaLpf`/`TmaHpf` cascades with their nodes: order 4 is -3 dB at the cutoff and
  matches the Butterworth magnitude at 3 x fc, order 3 is one first order plus one
  second order section, order 0 is a wire, a non f32 config is rejected, reinit
  retunes in place, and the nodes give the same gains as the classes. Also built and
  run with FPC.
- `test/smoke_spatial` – spatial audio, all checks analytic: `ma_vec3f` helpers and the
  speaker direction table, the three attenuation models with clamping, the cone and
  listener angular gain (incl. the 360 degree early out), the stereo panner in balance
  and pan mode (pan 0 and mono are wires), the spatializer per channel gains for a source
  at +X/-X/ahead (0.5/0.1 at 2 m: attenuation x the 0.2 floor), relative positioning,
  attenuation model none, a disabled listener (silence), the doppler ratio for a source
  approaching and receding, the cone, the 360 frame gain interpolation (starts at the old
  gain, arrives at the new one), min gain and master volume clamping, and
  `TmaSpatializerNode` inside a `TmaNodeGraph` (0.1/0.5 then 0.5/0.1 after moving the
  source). Also built and run with FPC.
- `test/smoke_filters` – every filter family measured against its own transfer
  function: the one pole sections (the `a = exp(-2 pi fc / fs)` coefficient, DC and
  cutoff gains, reinit), `lpf2`/`hpf2` at -3 dB at the cutoff with Q 0.707107,
  `bpf2` unity at the centre with both skirts down, `notch2` killing its centre,
  `peak2` boosting by `10^(gainDB/20)` at the centre, `loshelf2`/`hishelf2` lifting or
  cutting DC / Nyquist by gainDB while leaving the other end alone, the `ma_bpf`
  cascade (order 4 = two sections, peak = Q^2 at the centre, order 0 = a wire, reinit
  moves the band), and the nodes inside a `TmaNodeGraph` (a 20 kHz tone through
  `TmaLpf1Node`, a tone removed by `TmaNotchNode`). Also built and run with FPC.
- `test/smoke_resampler` – linear resampler without any reference implementation to
  compare against, so every check is a property of the signal: a straight line stays a
  straight line (slope 0.5 for a 2x upsample, 2.0 for a 2x downsample), a pass band sine
  keeps its RMS, its least squares amplitude and its frequency (zero crossing count), a
  tone above the cutoff of a 48k -> 16k conversion is attenuated, the stereo path is bit
  identical to two independent mono resamplers, the required input frame count really
  produces the requested output frames, the chunked loop (97 frame blocks) ends with the
  same total as one big block, reset reproduces the output bit for bit, rate changes and
  ratio changes reproportion the output, the 1:1 case has no filter and a one frame
  latency, and `TmaResampler` reports speex/custom as unsupported. Also built and run with
  FPC.
- `test/smoke_resource` – the decoded PCM cache, judged against a direct decode: two WAV
  files (48 kHz stereo, 44.1 kHz mono) and the MP3 vector are each loaded once and the
  cached frames must be bit identical to a fresh `TmaDecoder` run, frame and byte totals
  must match, the second `Load` is a hit and does not decode again, `CreateSource`
  reference counting makes `Unload` refuse while a source is alive and succeed afterwards,
  the background loader produces the same bytes through `LoadAsync`/`WaitFor` and its
  `OnLoadComplete` callback fires exactly once with `MA_SUCCESS` and the file key,
  `MaxCachedEntries` evicts the least recently used entry, `EvictUnused`/`UnloadAll`
  clear the cache, a missing file reports `MA_DOES_NOT_EXIST`, and the engine plays the
  same file twice with the same peak while decoding it only once, including a looping
  voice and a pitched (2x) playback of the cached sound. The encoded byte cache is
  checked on the same files: `LoadEncoded` stores the file size and no PCM at all,
  `CreateDecoderSource` reports the decoded length and format (`f32`, 2 ch, 48 kHz)
  before anything is read, the first 1024 frames must match a plain decode of the
  same file sample for sample, the entry cannot be unloaded while a decoder source
  holds it, an MP3 decodes from the cache too, and `PlaySoundEncoded` must render the
  same samples as `PlaySoundCached` (first difference -1) while the manager still
  reports an encoded entry. Also built and run with FPC.
- `test/smoke_generation` – waveform, pulse wave and noise generators, every check a
  property of the produced signal: the sine reaches its amplitude and its RMS is
  `amp/sqrt(2)`, 1 kHz over 48000 frames gives 1999 zero crossings (the half open
  interval), the square wave only ever holds ±amp with a 50.0021% positive share, the
  triangle and sawtooth hit their known phase points (frames 12/24/36, a 1 kHz cycle at
  48 kHz is 48 frames), a 25% pulse wave has a 0.250063 positive share, `SeekToPcmFrame`
  to frame 12012 lands on a sine peak and the 12000 frames after it match a fresh read
  (max diff 7.5e-9), doubling the frequency doubles the crossings, and every integer
  output format (s16/s24/s32/u8) is byte identical to `ma_convert_pcm_frames_format` on
  the float32 output. Noise: white has RMS 0.2888, lag 1 correlation -0.0061 and the same
  seed reproduces the same bytes while a different seed does not; pink has lag 1
  correlation 0.903, brownian 0.9947 with RMS 2.496 (the accumulator grows), and
  `DuplicateChannels` makes both channels equal (independent otherwise). Engine side:
  `PlaySoundSource` plays a generator through the mix, respects volume (0.4 x 0.5 = 0.2
  peak), keeps looping, survives a pitch change, releases on `Stop`, and a source handed
  to an uninitialised engine is freed and refused. 65 checks, all three lanes. Also built
  and run with FPC.

- `test/smoke_channelconv` – the channel converter, checked against the upstream tables and arithmetic: every one of the seven standard maps compared per channel by name for 1..8 channels, the alias maps (webaudio = flac, default = microsoft), the AUX overflow rule, `nil` meaning the default map, the rectangular weights resolved for known speaker pairs (`FL -> FL` is 1, a lone `FL` in a converter that must first pass 1:1 then fill, the centre spreading 0.5 into both front channels, `LFE` staying out of the front pair), each of the five paths taken by the documented input/output combination, the three mono expansion modes, custom weights, LFE synthesis on and off, every sample format at its extremes (u8 0/255, s16 ±32767, s24 ±8388607, s32 ±2147483647 must not wrap), the 12 bit fixed point weight conversion and the argument validation. The last block compares `TmaDataConverter` (which now delegates to this unit) with the converter itself sample for sample for 6->2, 6->1 and 1->4, so the two can no longer drift apart. 93 checks, all three lanes. Also built and run with FPC.

- `test/smoke_soundmap` – engine level channel mapping. A six channel source with one
  constant per speaker (FL 0.10, FR 0.20, FC 0.40, LFE 0.05, SL 0.08, SR 0.06) is
  rendered offline with `TmaSound.RenderPcmFrames`, so the expected output is plain
  arithmetic: simple mode keeps only FL/FR (0.10 / 0.20), rectangular mode gives
  `FL + FC/2 + SL/2 = 0.34` and `FR + FC/2 + SR/2 = 0.43`, a custom input map that swaps
  the front pair swaps the outputs, a stereo source into a stereo engine stays
  `passthrough` and a mono source into a six channel engine takes the `mono_in` path and
  is duplicated everywhere. The last block plays the same six channel WAV twice, once
  decoded straight to the engine layout and once decoded natively and folded down by the
  sound, and requires identical PCM (max diff 0) - that is what keeps the two decode
  paths from drifting apart. 24 checks, all three lanes. Also built and run with FPC.

- `test/smoke_duplex` – duplex devices on the Null backend, which pulls playback
  and pushes capture on one thread. One callback must carry both sides: `aOutput`
  and `aInput` are never nil, the frame count is the same for both directions, the
  output buffer carries the signal the callback wrote, and the capture side is the
  backend silence. Mismatched client layouts (different format or channel count) are
  refused with `MA_INVALID_DEVICE_CONFIG` before any backend is touched, and a
  matching one is still accepted afterwards. 13 checks, all three lanes. Also built
  and run with FPC.

- `test/smoke_effectchain` – per sound effect chains. A chain with only the default
  wire must reproduce the chunk bit for bit; a delay of four frames with decay 0 puts
  exactly four frames of silence in front of a constant; and a one tap echo on a unit
  impulse gives the textbook response `1 / 0.5 / 0.25 / 0.125` at 0, 150, 300 and
  450 ms while rendering 24000 frames, which crosses six 4096 frame refills and
  therefore proves the push/pull stays sample aligned across chunks. The last check
  renders four more seconds and expects the sound to end on its own once the chain
  has been quiet, instead of hanging. A reverb in the chain must stay finite and
  bounded. 21 checks, all three lanes. Also built and run with FPC.

- `test/smoke_engspatial` – engine level spatialisation. `TmaSound.CreateSpatializer`
  must build the chain once, at the engine's channel count on both sides; a source at
  the listener stays centred and keeps its level; a source 1 m to either side mirrors
  (measured 0.500/0.100 and 0.100/0.500); the inverse model with rolloff 1 gives a
  ratio of exactly 1/16 at 16 m, and raising `MinDistance` to 16 removes the
  attenuation; finally moving the listener 10 m right while the source sits 5 m right
  produces the same gains as moving the source 5 m left. 16 checks, all three lanes.
  Also built and run with FPC.

- `test/smoke_infra` – the infrastructure layer and the result codes. Every `MA_*`
  value is checked against `miniaudio.h` (for example `MA_AT_END = -17`,
  `MA_NOT_IMPLEMENTED = -29`, `MA_INVALID_DEVICE_CONFIG = -206`, `MA_CANCELLED = -51`)
  so the numbers cannot drift away from the C enum again. Then the gainer
  (passthrough, half gain, master volume, per channel gains, a four frame ramp
  1.0/0.75/0.5/0.25 that holds afterwards, and a timer-only call that advances the ramp
  without touching a buffer), the fader (four frame ramp, equal volumes acting as a pure
  gain, `SetFadeEx` start offset of two frames, s16 rejected with
  `MA_NOT_IMPLEMENTED`), the VFS (missing file, write then read back, `info`,
  `seek`/`tell`, whole file read, double close), the slot allocator (uniqueness, order,
  out of memory when full, double release refused), the fence (counting, timeout signal,
  release), both notification styles, and the job queue (four jobs run in order on the
  worker thread, empty queue times out, a capacity two queue refuses the third post,
  `Quit` makes `Next` return `MA_CANCELLED`), the resampled frame count helper, the
  duplex ring buffer (capacity of five internal periods, two periods of warm up) and the
  paged audio buffer (append, read across a page boundary, `MA_AT_END`, seek forward and
  back, seeking past the end refused, zero filled pages, freeing a detached page).
  187 checks, all three lanes. Also built and run with FPC.

- `test/smoke_fpc` – Lazarus `.lpi` project that rebuilds `smoke_device` with FPC.
- `test/_matrix` – per-target DCUs from the compile matrix.

Typical command (Win32, from a shell):

```
dcc32 -B -Q -NSSystem -U<repo> -U"%BDS%\lib\win32\release" -NU<out>\dcu -E<out> smoke_device.dpr
```

## Demo

Four VCL lessons plus a launcher, all in `<demos>` (`<demos>\README_MiniAudio_DemoGuide.md` is the
index). They are written to be **shown to somebody**, not to test the library: every window
starts with a sentence saying what you are looking at, the controls are the interesting part
of the pipeline, and the scope draws what the callback actually wrote.

- **launcher** — folder: `<demos>\_950_MiniAudioDemoCenter`; what it shows: pick a lesson, read what it demonstrates, start it
- **1** — folder: `<demos>\_951_MiniAudioHello`; what it shows: `ma_context_init` -> `ma_device_config_init` -> `ma_device_init` / `ma_device_start`; four waveform buttons and two sliders, live scope of the callback output
- **2** — folder: `<demos>\_952_MiniAudioPlayer`; what it shows: `ma_decoder` + raw device: open/drag-drop WAV, MP3, FLAC, play/pause/stop/loop, volume, and a seek bar that works because the playhead is a frame index
- **3** — folder: `<demos>\_953_MiniAudioSynth`; what it shows: `ma_waveform` / `ma_pulsewave` / `ma_noise` inside the callback, eight sources, duty cycle, five note buttons, tremolo LFO
- **4** — folder: `<demos>\_954_MiniAudioSpatial`; what it shows: `TmaSound.CreateSpatializer` + `SetPosition`: a source on a flattened orbit, four distance models, doppler with the ratio printed live

Every lesson is a single `.dpr` with no `.dfm` (the form is built in code), keeps
`build.bat` compiling through `dcc32` with the library path in `MINIAUDIO_SRC` (default
`<core-lib>\Render\MiniAudio`), and keeps no absolute paths in the `.dproj` (`$(MINIAUDIO_SRC)`
and `$(BDS)` only). Each one also answers `-smoke` so a build can be verified without a
mouse:

```
_951_MiniAudioHello.exe   -smoke                 -> backend=WASAPI callbacks=94 frames=69693 peak=0.200
_952_MiniAudioPlayer.exe  -smoke media\x.mp3     -> callbacks=95 underruns=0 frames=64393 total=352800
_953_MiniAudioSynth.exe   -smoke                 -> eight lines, each direct=0.200 opened=True peak=0.200
_954_MiniAudioSpatial.exe -smoke                 -> frames=94838 sounds=1 doppler=0.9552..1.0495
```

The four numbers above are from `Win11-TestHost` (Delphi 13, `dcc32` 37.0.59082.6021), which is
the machine the lessons are developed on now; the sources themselves live on the `\\fileserver`
share (`<core-lib>` / `<demos>`), so any machine that maps those drives sees the same files.

A shared UI rule applies to all five windows (user preference, kept in
`<demos>\README_MiniAudio_DemoGuide.md`): body text is never smaller than 12pt, and the 116 px header
carries two lines — `What it is for: ...` and `Click path: A -> B -> C` — so a window explains
itself and its exact clicks without a narrator.

Two things the lessons had to fix rather than document:

- a code-built VCL form must override `Create` to call `inherited CreateNew(AOwner)` and be
  created with `Application.CreateForm`, otherwise it is not the `MainForm` and the message
  loop has nothing to show (the FMX version of this bug is what left the Android APK on its
  splash screen);
- the spatializer publishes `DopplerPitch` but does not apply it, so `TmaSound.Mix` now folds
  it into the same resampler as `Pitch` (`ratio := FPitch * doppler`). Without that the
  doppler number moved and the audio did not. Note also that a source on a *circle* has no
  radial velocity component, so its doppler ratio is exactly 1.0 at any speed; the lesson
  uses a flattened ellipse so the effect exists at all.

### Regression harness

`<core-lib>\Render\MiniAudio\test\regression_950\_950_MiniAudioDemo` (FMX, moved out of `<demos>` when the
lessons were rewritten) is the old all-in-one bench: 34 automated lanes over the whole
surface, with `.dpr`, `.dproj`, `.fmx`:

- no absolute paths inside the project (the library must be on the IDE search path);
- `-selftest` runs headless (device enumeration, WAV round trip, engine mix on the Null
  backend, MP3 decode of the smoke test vector, and one second through a node graph chain
  `decoder -> LPF -> reverb -> endpoint`, with the engine mix routed through a `TmaSoundGroup`
  bus) and exits.
- two more switches make the UI itself checkable from a script, without a mouse:
  `-screenshot:<file>` paints the finished form into a PNG (every child is rendered into a
  bitmap, so it also works on a session with no visible desktop) and exits, while
  `-click:<btnName>[|<btnName>...]` fires those buttons' `OnClick` after the first paint,
  logs `Click: <name>` for each one, and then exits (add `-screenshot:` to capture the
  result). Running `-click:btnGenPlay|btnGenNoise -screenshot:gen.png` opens the real
  WASAPI endpoint, starts both generator voices and ends with
  `Engine stopped, peak was 0.318`.
- one FMX trap worth recording: Delphi 13 streams a control's position as
  `Position.X` / `Position.Y`, **not** `Left` / `Top`. A hand edited `.fmx` that still uses
  `Left`/`Top` compiles and runs, but every control silently stays at 0,0 - which looked
  exactly like the memo covering the buttons. `-selftest` now logs
  `Layout: client 900x640, memo 16,136 868x484, gen 176,92` so a wrong layout shows up in
  the log instead of only on screen.
- `Graph: LPF + reverb` plays the MP3 vector through that same chain on the default
  device, with the device data callback pulling `TmaNodeGraph`.
- `Spatial: orbit` sends the same vector through `TmaSpatializerNode`: the source circles
  the listener (3 m radius around z = -2, 0.15 Hz) with its analytic velocity, so the
  per channel panning, the distance attenuation and the doppler ratio all move. The
  `-selftest` renders two seconds of that orbit headlessly and logs the doppler range and
  the left/right peaks, e.g. `Spatial: 88576 frames orbiting (pitch 1.0000..1.0046),
  peak 0.090, L/R peaks 0.027/0.090`.
- `Filters: wah sweep` runs the vector through `TmaBpfNode` (order 2) and retunes the
  cutoff before every block with `TmaBpf.Reinit`: a 0.2 Hz cosine sweep, logarithmic
  from 300 Hz to 3 kHz. The `-selftest` renders three seconds of it headlessly and logs
  `Filters: 132608 frames through the wah sweep (300..3000 Hz), peak 0.289`.
- `Engine: pitch` cycles the pitch of the running engine tone (1.0, 1.26, 1.6, 2.0, 0.5),
  which is audible because the looping tone is resampled on the fly. The `-selftest` plays
  the round trip WAV twice, once at unity pitch and once at 2x, and logs the frame counts,
  e.g. `Pitch: 5287 frames at 1.0x, 3360 at 2.0x (0.64 of the length), peak 0.250`.
- `Cache: play` starts the engine on the resource manager and plays the same tone through
  `PlaySoundCached`: the first click decodes the file, every further click adds another
  voice from the very same cached PCM and logs the counters, e.g. `Cache: 2 sound(s),
  misses 1, hits 1, 1 entries, 24000 frames cached`. The `-selftest` plays the file twice
  headlessly and logs `Cache: 2 cached plays, 24480 frames each, 1 decode(s), 1 hit(s),
  24000 frames cached, peak 0.200`.
- `Gen: triangle 220 Hz` builds a `TmaWaveform` (triangle, 0.35 amplitude, 220 Hz, stereo
  f32) and hands it to `TmaEngine.PlaySoundSource` at volume 0.6, which loops it: a
  generator is a `TmaDataSource`, so it plays like any other source with no file at all.
  `Gen: pink noise` adds a looping `TmaNoise` voice (pink, amplitude 0.2, volume 0.5) on
  top of it. The `-selftest` renders half a second of each headlessly and logs
  `Gen: sine 440 Hz, peak 0.500, RMS 0.354, 439 zero crossings in 0.50 s` and
  `Gen: pink noise seed 7, peak 0.300, RMS 0.191 over 0.50 s`.

- `Channels: 5.1 -> stereo` builds a six channel converter in both mixing modes, prints the
  Microsoft 6 map by name and the real weight rows (`Chan: FL <- FL 1.00 FR 0.00 FC 0.50 LFE 0.00 SL 0.50 SR 0.00`),
  then pushes a buffer in which only the centre channel is hot: rectangular arrives at 0.50/0.50,
  simple mode at 0.00/0.00 because FC has no matching output, and a 1->6 buffer shows the mono
  channel duplicated into every speaker. The same routine runs inside `-selftest`.

- `Channels: 5.1 audible` plays a real six channel source (220 Hz FL/FR, 330 Hz centre,
  440/550 Hz sides, empty LFE) into the two channel engine: the default simple mode
  drops everything but FL/FR, and one `SetMixMode(rectangular)` call brings the centre and
  the sides into the front pair. The log records both paths and the final peak
  (`Engine stopped, peak was 0.350`).

- `Effects: 150 ms echo` runs the numeric check first: a 15 ms 660 Hz pluck goes
  through `TmaSound.CreateEffects` with `SourceNode -> endpoint` (dry) plus
  `SourceNode -> TmaDelayNode(150 ms, wet 0.5, decay 0.5, delayed start) -> endpoint`,
  renders half a second offline and prints the peak of every 150 ms window. The dry
  peak is 0.724 and the two echoes come back at 0.362 and 0.181, exactly half and a
  quarter, which also proves the tail is rendered after the pluck ends. The button then
  plays the same pluck and chain on the real device so the echo is audible.

- `3D: engine spatial` prints the measured left/right peak of the same 440 Hz tone at
  four positions (5 m left, 5 m right, at the listener, 8 m in front), all through
  `TmaSound.SetPosition` on the sound's own spatializer, and then plays the tone as a
  looping source 5 m to the right so the panning is audible.

- `Cache: encoded mp3` prints the encoded cache numbers first: the MP3 vector is kept
  as its 8225 bytes on disk (no decoded PCM copy), and one second rendered through
  `PlaySoundCached` and through `PlaySoundEncoded` matches to 1e-8 with the same peak
  (0.2481 / 0.2481). The button then plays the file straight out of the encoded cache.

- `Infra: gain + jobs` is the one button that needs no audio device. It prints the result
  code descriptions (`MA_AT_END = -17` "At end", `MA_TIMEOUT = -34` "Timeout"), the gainer
  ramp (1.000 / 0.875 / 0.750 / 0.625 for a four frame ramp to 0.5), the fader ramp
  (1.000 / 0.750 / 0.500 / 0.250), a read across two paged buffer pages (6 of 8 frames,
  1 .. 6), the slot allocator refusing a sixth request out of five and reusing slot 2, and
  four jobs run by `TmaJobThread` (count 4, code sum 10). It is also part of `-selftest`,
  so the infrastructure units are covered by the demo automation.

## Known gaps (not hidden)

1. **Decoders**: WAV, FLAC and MP3 are decoded natively. Vorbis returns
   `MA_NOT_IMPLEMENTED`, exactly like upstream: `miniaudio.h` does not contain a Vorbis
   decoder, it only ships an optional adapter around third party *stb_vorbis*
   (`STB_VORBIS_INCLUDE_STB_VORBIS_H`), and that library is not part of the header. Porting
   it would mean porting a second, independent library, so `ma_encoding_format_vorbis`
   stays a hook. The FLAC reader loads the audio frames into memory and seeks by
   restarting from the first frame, which is correct but linear in time; the MP3 decoder
   decodes the whole stream up front (with Xing/LAME gapless trimming) and then serves
   frames from memory. One detail of the MP3 port deserves a note: LAME stores its encoder
   delay and padding relative to the decoder's own 529 frame queue, so `ParseXing` adds 529
   to the delay and subtracts it from the padding to keep the overall length right (the
   same convention minimp3's `mp3dec_ex` uses).
2. **Backends**: WinMM, WASAPI (shared mode, float32 mix format, event driven pump), ALSA
   and CoreAudio are real and have all been driven against hardware: WinMM/WASAPI on
   Windows, ALSA on a Debian 13.7 machine whose default PCM is a `null` device, and
   CoreAudio on a Mac mini running 10.13.6, where the backend opened "Built-in Output",
   ran the render callback for two seconds at the device rate (75k-90k frames per
   two second run, the low end being HAL start latency) and produced a non silent
   signal. The CoreAudio implementation is an AudioUnit default output unit for playback, a HAL
   output unit driven by `AudioUnitRender` for capture, and `AudioObjectGetPropertyData`
   for enumeration; it also runs on the FreeBSD and Linux hosts as the Null backend
   because Apple's frameworks are absent there. AAudio (Android) is implemented too: a
   configured `AAudioStreamBuilder` per direction, low latency performance mode, data
   callback driven playback/capture, state change waits on start/stop, and default-only
   enumeration because AAudio has no enumeration API. It links statically against
   `libaaudio.so`, so the application needs a minimum SDK of 26. Since the Android work
   the port also produces a signed APK from `msbuild` alone
   (`test\android\README.md`); the APK installs and starts on an API 30 x86_64 emulator,
   but the Delphi 13 RTL dies inside `ANativeActivity_onCreate` before the Pascal body
   runs, and a blank FMX application dies at the same instruction on both ARM ABIs, so
   AAudio still has no on-device runtime measurement. Two host defects were found on the
   way and fixed: the app was built with `TForm.CreateNew(Application)`, which never
   becomes `Application.MainForm`, so FMX had no window to show and a real phone stayed
   on the launch screen for ever - `Application.CreateForm` plus a form class whose
   `Create` calls `CreateNew` is the pattern that works (verified on Win32 with
   `test\fmx_visible_check`); and the Android suite used the engine without `Start`, so
   its mix counters could only ever read zero. WASAPI capture shares the playback
   code path but this machine exposes no capture endpoint, so only playback was exercised.
3. **Engine layer**: `TmaEngine`/`TmaSound` implement a flat mix list: file playback,
   per sound volume, looping, linear fade, master volume, peak meter. `Z.MiniAudio.NodeGraph`
   adds the pull driven node graph with arbitrary routing, splits, channel combining,
   `ma_lpf`/`ma_hpf` biquad cascades, delay and reverb. It is wired into `TmaEngine` per
   sound: `TmaSound.CreateEffects` builds a graph at the engine format with a push source
   node (`TmaPcmSourceNode`), the default wire `SourceNode -> endpoint` is bit exact, and
   the caller re-routes `SourceNode` through effects (`SourceNode -> delay -> endpoint`
   while the direct wire keeps the dry path) before the chunk is mixed. Because a chain
   can still hold energy after the decoder ends, a sound with effects keeps rendering
   silence into the graph until the chain has been quiet for a second (ten seconds at
   most), so echo taps and reverb tails are not cut. Spatialisation is available as
   `TmaSpatializerNode` (panner, attenuation models, cone, per channel panning, doppler)
   and is also available as a sound property: `TmaSound.CreateSpatializer` rebuilds the
   chain as `SourceNode -> spatializer -> endpoint` at the engine format, `SetPosition`
   moves the source and `TmaEngine.SetListenerPosition`/`SetListenerDirection` move the
   listener of every spatialised sound at once (tested in `smoke_engspatial`). The
   listener itself is `TmaEngine.Listener`, one master copy per engine: a spatializer
   created later is seeded from it (`TmaSpatializerNode.Listener` is owned by the node and
   is never shared), so setting the listener before or after playing gives the same room,
   and `TmaEngine.SyncListener` pushes a hand written `Listener` state into the sounds
   that are already playing. What is
   now in the engine: per sound channel mapping. `TmaSound.SetMixMode`/`SetChannelMapIn`
   fold a source whose layout differs from the engine's down with the channel converter,
   `PlaySoundFile(..., aNativeChannels: True)` keeps the file layout instead of decoding
   straight to the engine's, `ConversionPath`/`SourceChannels` report what happened and
   `RenderPcmFrames` exposes the same mix code for offline rendering. Changing either
   setting drops the buffered chunk, so a remap takes effect at the next block instead of
   after up to 4096 frames.
   The resource manager is implemented (`Z.MiniAudio.ResourceManager`, used by
   `TmaEngine.PlaySoundCached`/`PreloadSound`/`PlaySoundEncoded`) with both upstream cache
   modes: decoded f32 PCM at one fixed output format, and the encoded byte cache
   (`LoadEncoded`, upstream's "never decode" mode) where every stream decodes from the
   bytes held in memory. Two differences to upstream: a decoder source copies the
   compressed bytes once per open instead of pointing into the manager's buffer, and the
   job queue is a single loader thread with a priority ordered request list plus an
   `OnLoadComplete` callback rather than upstream's job graph with its own notification
   queue; the custom decoding backend hook is not ported. Eviction is a last-use sweep
   over the entry list, which is fine for the entry counts an engine holds.
   Pitch is implemented (`TmaSound.Pitch`, a `TmaLinearResampler` in front of the mix), and
   the resampler itself is now a unit of its own (`Z.MiniAudio.Resampler`). `ma_sound_group` is present as `TmaSoundGroup` (nestable
   buses with gain, linear fade and peak meter) and is tested. Note that upstream 0.11.26 has no pan or attenuation node
   types of its own - panning and attenuation live inside the spatializer node, which is
   what this port follows. The spatializer is f32 only and requires channelsIn =
   channelsOut (the graph has a fixed channel count, so no channel map conversion is
   needed); multichannel output beyond 8 channels has no default speaker map. The graph
   itself is single threaded, like miniaudio is
   used in practice; the lock free bus bookkeeping of `ma_node_attach_output_bus` is
   reduced to plain list bookkeeping. Odd order `ma_lpf/ma_hpf` use a first order bilinear
   section instead of miniaudio's one pole approximation, so odd orders get the textbook
   Butterworth magnitude.
   Generators (`Z.MiniAudio.Generation`) follow upstream's arithmetic literally, which has
   three consequences worth knowing before using them. First, `ma_lcg_rand_f64` returns
   `state / 0x7FFFFFFF`, i.e. 0..1 and not -1..1, so **white noise is unipolar** (0..amp,
   DC = amp/2), pink noise drifts around a positive DC (0.383 at amplitude 0.5 in the
   test) and the brownian accumulator settles near 100, giving roughly `2.5 x amp`; that
   is what `miniaudio.h` does, and the port keeps it rather than "fixing" it. Our LCG runs
   in Int64 because it relies on signed 32 bit overflow in C, which is undefined behaviour:
   the sequence differs from a C build, the statistics do not. Second, `ma_noise_set_type`
   refuses to switch class: `TmaNoise.SetType` returns `MA_SUCCESS` when the type is
   unchanged and `MA_INVALID_OPERATION` otherwise, exactly like upstream's assert stub.
   Third, there is no
   `ma_lfo` in 0.11.26 (the header only mentions it in comments about the removed older
   API), so no LFO unit was written; a waveform plus `SetFrequency` covers the same ground.
   The channel converter (`Z.MiniAudio.ChannelConverter`) is complete in behaviour but
   not in optimisation: upstream's SSE2 fast path for the weights conversion is not ported
   (the scalar loops are used on every target, so the results are identical and only speed
   differs), the heap allocator entry points (`ma_channel_converter_get_heap_size`,
   `init_preallocated`) are replaced by dynamic arrays, and the u8 weights path keeps
   upstream's own quirk: it reads the input as s16 through the u8 pointer, so the read
   starts at -128 of the destination range and is clipped back, which is what `miniaudio.h`
   actually does. `TmaDataConverter` now delegates all channel mixing to this converter
   instead of keeping its own approximate matrix, and `smoke_channelconv` compares the two
   sample for sample.
4. **Duplex**: `ma_device_type_duplex` runs both directions off one callback, the way
   upstream does it: playback fills the output block, capture fills the input block and
   the application sees a single call with both buffers of the same frame count. The
   client format and channel count have to match between the two sub configs (upstream
   allows them to differ, this port refuses with `MA_INVALID_DEVICE_CONFIG` because it
   drives one shared client layout). Verified on the Null backend, which is the only
   duplex endpoint available here: WASAPI duplex was not run because this machine has no
   capture endpoint.
5. **Runtime testing** was done on Windows (Win32/Win64 + FPC). Linux/Android/macOS/iOS
   were cross-compiled only; no device could be exercised on those systems from this
   machine.
6. **Infrastructure layer**: `ma_gainer`, `ma_fader`, `ma_vfs`, `ma_slot_allocator`,
   `ma_fence`, `ma_async_notification_*`, `ma_job_queue`/`ma_device_job_thread`,
   `ma_duplex_rb` and `ma_paged_audio_buffer` are ported and covered by `smoke_infra`
   on Win32, Win64 and FPC. Four deliberate differences: the slot allocator, the page
   chain and the job queue serialise their bookkeeping with a lock where upstream uses
   atomics (same observable contract: one producer, one consumer); `ma_job_queue` is a
   fixed capacity ring of `TmaJob` objects rather than an intrusive pointer queue, so a
   post allocates; `ma_engine_node` (upstream's internal engine building block) has no
   counterpart because `TmaEngine`/`TmaSound` implement the same mixing directly; and the
   SSE2 gainer path is not implemented separately, only the scalar arithmetic it wraps.
   `ma_result_description` and `ma_calculate_frame_count_after_resampling` are ported
   verbatim, and every `ma_result` value now matches `miniaudio.h` 0.11.26 numerically
   (an earlier revision used self-invented codes; `smoke_infra` asserts the numbers so it
   cannot regress). The procedural PCM layer of the header lives in `Z.MiniAudio.Pcm`
   (`ma_copy_pcm_frames`, `ma_silence_pcm_frames`, `ma_offset_pcm_frames_ptr`,
   `ma_clip_pcm_frames`, the volume factor family, `ma_mix_pcm_frames_f32`,
   `ma_blend_f32`, interleave/deinterleave, `ma_version_string`,
   `ma_log_level_to_string`), so the free functions a C tutorial mentions are callable
   from Pascal too.
7. **API coverage** is tracked subsystem by subsystem in `COVERAGE.md`. Of the 1187
   `MA_API` entry points, roughly 60 are platform primitives (`ma_mutex`, `ma_atomic`,
   `ma_thread`, ...) or the optional `dr_*`/`stb_vorbis` adapters, which have no Pascal
   counterpart to port by design; Vorbis is the only subsystem left as a hook.
   Everything else is reachable as a class method or as one of the free functions in
   `Z.MiniAudio.Pcm`, `Z.MiniAudio.Types` and `Z.MiniAudio.Utils`.

## Layout

```
<core-lib>\Render\MiniAudio\
  Z.MiniAudio*.pas        library units
  build\compile_matrix.ps1
  test\<case>\            project + dcu + run.log
  _ref\miniaudio.h        upstream reference (0.11.26)
```

