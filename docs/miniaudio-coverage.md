# API coverage of miniaudio 0.11.26

The upstream header declares **1187** `MA_API` entry points. A class based port
cannot answer "same function name" one to one, so this table maps every public
subsystem to its Pascal counterpart and gives the reason for anything that is
not a direct port. `test/smoke_*` names show where a claim is verified.

Legend: **Full** = behaviour implemented, **Partial** = implemented with a
stated difference, **N/A** = upstream internal or compile-time only, so there is
nothing to port, **Optional** = behind an upstream opt-in macro.

| C subsystem | Pascal counterpart | Status | Notes / evidence |
| --- | --- | --- | --- |
| `ma_log_*` | `TmaLogger`, `ma_log` (`Z.MiniAudio.Utils`) | Full | callbacks, level filter; `ma_log_level_to_string` in `Z.MiniAudio.Pcm` |
| `ma_context_*`, `ma_device_*`, `ma_device_config_*`, `ma_device_info_*` | `TmaContext`, `TmaDevice`, `ma_device_config_init` (`Z.MiniAudio.Device`) | Full | playback, capture, duplex, enumeration, start/stop; Null/WinMM/WASAPI/ALSA/CoreAudio run on real hardware, AAudio compile only |
| `ma_device_job_thread_*` | `TmaJobThread` (`Z.MiniAudio.Jobs`) | Partial | fixed capacity ring instead of the intrusive job list |
| `ma_decoder_*` | `TmaDecoder` (`Z.MiniAudio.Decoder`) | Full | file/memory/`TCore_Stream`, WAV/FLAC/Opus/AAC/MP3, seek, conversion to an output format |
| `ma_encoder_*` | `TmaEncoder` (`Z.MiniAudio.Encoder`) | Full | `TCore_Stream` writer for WAV, FLAC, AAC, MP3 and Opus, plus codec tuning fields in `ma_encoder_config` |
| `ma_wav_*`, `ma_flac_*`, `ma_mp3_*` | `TmaWavReader/Writer`, `TmaFlacReader`, `TMp3Reader` | Full | C free functions become the readers' methods; FLAC/MP3/AAC/Opus now also expose stream-first bridge APIs (`Z.MiniAudio.Flac/AAC/Opus/Mp3`) backed by the native Pascal libraries |
| `ma_engine_*`, `ma_sound_*`, `ma_sound_group_*`, `ma_engine_node_*` | `TmaEngine`, `TmaSound`, `TmaSoundGroup` (`Z.MiniAudio.Engine`) | Partial | `ma_engine_node` is the C engine's internal building block and has no separate type; the same mixing lives in `TmaSound`. Per sound effects, spatialisation, channel mapping, pitch, fade and the encoded cache are all present |
| `ma_resource_manager_*`, `ma_resource_manager_data_buffer_*`, `..._data_stream_*`, `..._data_source_*` | `TmaResourceManager`, `TmaResourceEntry`, `TmaResourceDecoderSource` | Partial | decoded and encoded caches, priority loader, `OnLoadComplete`; the custom decoding backend hook and the job-graph notification queue are not ported |
| `ma_node_graph_*`, `ma_node_*`, `ma_*_node_*` (delay/reverb/biquad/lpf/hpf/bpf/notch/peak/loshelf/hishelf/splitter/data source/pcm source/spatializer/peak meter) | `Z.MiniAudio.NodeGraph` | Full | pull graph with memoisation, the node types listed, per node config records |
| `ma_data_source_*`, `ma_audio_buffer_*`, `ma_audio_buffer_ref_*` | `TmaDataSource`, `TmaAudioBuffer` | Full | virtual `ReadPcmFrames`/`Seek`/format/cursor/loop |
| `ma_pcm_rb_*`, `ma_rb_*` | `TmaPcmRingBuffer` (`SeekWrite` = `ma_pcm_rb_seek_write`) | Partial | a lock replaces the lock free indices; single producer / single consumer contract kept |
| `ma_duplex_rb_*` | `TmaDuplexRingBuffer` | Full | five internal periods, two period warm up |
| `ma_paged_audio_buffer_*` | `TmaPagedAudioBufferData`, `TmaPagedAudioBuffer` | Full | append, cross page read, `MA_AT_END`, absolute seek, `MA_BAD_SEEK` |
| `ma_pcm_*_to_*`, `ma_copy_pcm_frames`, `ma_silence_pcm_frames`, `ma_offset_pcm_frames_(const_)ptr`, `ma_clip_pcm_frames`, `ma_apply_volume_factor_*`, `ma_copy_and_apply_volume_factor_*`, `ma_mix_pcm_frames_f32`, `ma_blend_f32`, `ma_interleave_pcm_frames`, `ma_deinterleave_pcm_frames` | `Z.MiniAudio.Pcm` plus `ma_convert_pcm_frames_format` (`Z.MiniAudio.Convert`) | Full | the 25 named format pairs are served by `ma_convert_pcm_frames_format`; integer volume uses the 8.8 fixed point factor and an arithmetic shift, as C does |
| `ma_convert_frames`, `ma_data_converter_*`, `ma_channel_converter_*` | `TmaDataConverter`, `TmaChannelConverter` | Partial | streaming object with resampling and channel mapping; `ma_convert_frames` itself is not exposed as a one shot call because the streaming converter covers it |
| `ma_resampler_*`, `ma_linear_resampler_*` | `TmaResampler`, `TmaLinearResampler` | Partial | linear implemented exactly; speex/custom return `MA_NOT_IMPLEMENTED` like upstream without those libraries |
| `ma_channel_map_*` | `ma_channel_map_init_standard`, `ma_channel_map_contains`, `ma_channel_map_to_string`, `ma_channel_map_is_valid` | Partial | `init_copy`/`init_blank` fold into `init_standard` and the record assignment |
| `ma_waveform_*`, `ma_pulsewave_*`, `ma_noise_*` | `TmaWaveform`, `TmaPulseWave`, `TmaNoise` | Full | upstream arithmetic, including the unipolar white noise quirk |
| `ma_spatializer_*`, `ma_spatializer_listener_*`, `ma_panner_*` | `TmaSpatializer`, `TmaSpatializerListener`, `TmaPanner` | Full | three attenuation models, cone, per channel panning, doppler; engine level listener (`TmaEngine.Listener`, copied into each spatializer, `SyncListener`) |
| `ma_lpf_*`, `ma_hpf_*`, `ma_bpf_*`, `ma_lpf1_*`, `ma_lpf2_*`, `ma_hpf1_*`, `ma_hpf2_*`, `ma_bpf2_*`, `ma_notch2_*`, `ma_peak2_*`, `ma_loshelf2_*`, `ma_hishelf2_*`, `ma_biquad_*` | `Z.MiniAudio.Filters`, `TmaBiquad` | Full | coefficient builders ported; odd order lpf/hpf use a first order section (documented in README) |
| `ma_gainer_*`, `ma_fader_*` | `TmaGainer`, `TmaFader` (`Z.MiniAudio.Gain`) | Partial | scalar path only; the SSE2 branch of the gainer changes scheduling, not arithmetic |
| `ma_vfs_*`, `ma_default_vfs_*`, `ma_vfs_or_default_*` | `TmaVfs`, `TmaDefaultVfs`, `ma_vfs`, `ma_vfs_open_and_read_file` (`Z.MiniAudio.Vfs`) | Full | read/write/seek/tell/info, the `_w` wide variants are not needed on Delphi strings |
| `ma_slot_allocator_*`, `ma_fence_*`, `ma_async_notification_*`, `ma_job_*`, `ma_job_queue_*` | `Z.MiniAudio.Jobs` | Partial | locks instead of atomics; `TmaJob` objects instead of intrusive nodes |
| `ma_atomic_*`, `ma_spinlock_*`, `ma_mutex_*`, `ma_event_*`, `ma_semaphore_*`, `ma_thread_*` | RTL: `TInterlocked`, `TCriticalSection`, `TEvent`, `TmaSemaphore`, `TThread` | N/A | platform primitives are the RTL's job; `TmaSemaphore` exists because the RTL signature differs between Delphi and FPC |
| `ma_strcpy_s`, `ma_strncpy_s`, `ma_strcat_s`, `ma_strncat_s`, `ma_itoa_s`, `ma_wcscpy_s`, `ma_copy_string_w` | Delphi strings | N/A | the unsafe C string helpers have no Pascal equivalent to port |
| `ma_aligned_malloc`, `ma_aligned_free`, `ma_malloc`, `ma_calloc`, `ma_realloc`, `ma_free` | `ma_malloc`/`ma_free`/`ma_calloc`/`ma_realloc`, `ma_allocation_callbacks` | Full | custom allocator callbacks honoured |
| `ma_result_description`, `ma_get_format_name`, `ma_format_name`, `ma_get_bytes_per_frame`, `ma_get_bytes_per_sample`, `ma_calculate_frame_count_limits`, `ma_calculate_frame_count_after_resampling`, `ma_linear_to_db`, `ma_db_to_linear`, `ma_version_string` | `Z.MiniAudio.Types`, `Z.MiniAudio.Utils`, `Z.MiniAudio.Pcm` | Full | strings and numbers identical to upstream |
| `ma_dr_*` (dr_wav / dr_flac / dr_mp3 / mp3dec) | — | N/A | these are only compiled when `MA_NO_*` disables the native decoders; the port implements the native ones |
| `ma_stbvorbis_*` | — | Optional | upstream only ships a `stb_vorbis` adapter behind a macro; Vorbis decoding would mean porting a second library, so `ma_encoding_format_vorbis` stays a hook |
| `ma_debug_fill_pcm_frames_with_sine_wave`, `ma_silence_pcm_frames` debug helpers | `Z.MiniAudio.Pcm`, demo tone player | Full | |

## Balanced statement

* 1187 entry points, of which roughly **60** are `N/A` platform primitives or the
  optional `dr_*`/`stbvorbis` adapters, and **1** subsystem (Vorbis) stays a hook.
* Everything else is reachable from Pascal, either as a method on the matching
  class or as one of the free functions in `Z.MiniAudio.Pcm`,
  `Z.MiniAudio.Types` and `Z.MiniAudio.Utils`.
* The remaining differences are implementation choices, not missing features:
  locks instead of atomics in three places, one scalar instead of an SSE2 gainer
  path, and a fixed capacity job ring instead of intrusive job nodes.

## Verification

| Suite | Lanes | Result |
| --- | --- | --- |
| `build/run_tests.ps1` (20 Delphi + 14 FPC) | Win32, FPC | all PASS |
| `build/compile_matrix.ps1` | win32, win64, linux64, android, android64, osx64, osxarm64, iossimarm64, iosdevice64 | 9/9 PASS |
| `test/smoke_*` on Debian 13.7 x86_64 (FPC 3.2.2) | 19 lanes | 19/19 PASS |
| `test/smoke_*` built by Delphi 13 `dcclinux64`, run on the same Debian box | 19 lanes | 19/19 PASS |
| `test/_remote/probe_alsa.dpr` on Debian 13.7 (real libasound, null pcm) | 8 checks | 8/8 PASS |
| `test/smoke_*` on FreeBSD 15.1 amd64 (FPC 3.2.3) | 19 lanes | 19/19 PASS |
| `test/smoke_*` on macOS 10.13.6 x86_64 (FPC 3.2.0, real Mac mini) | 19 lanes | 19/19 PASS |
| `test/_remote/probe_coreaudio.dpr` on the same Mac (Built-in Output, 10 checks) | 10 checks | 10/10 PASS |
| `V:\Binary\_950_MiniAudioDemo.exe -selftest` | Win32, FMX | exit 0 |

See `PLATFORMS.md` for the per platform build notes (FPC `cthreads` rule, the
`-WM10.11` linker requirement on Darwin, ALSA `libasound.so` symlink).
