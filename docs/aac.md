# Z.AAC — 纯 Pascal AAC-LC 编解码库（版本 1.1）

`Z.AAC` 是一套独立的纯 Pascal 实现的 AAC-LC（ISO/IEC 14496-3）编码器与解码器，支持 ADTS 码流与 M4A（ISO BMFF / MP4 音频容器）封装，并提供完整的 `TCore_Stream` 内存流 API。代码不依赖外部编解码动态库，可在 FPC 与 Delphi 下编译，支持 13 种标准 AAC 采样率、单声道与立体声。

当前门面版本：`AAC_LIBRARY_VERSION = '1.1'`。

## 目录与单元

- **`Z.AAC.Types.pas`** — 基础类型、ADTS 头解析与构建、采样率索引映射
- **`Z.AAC.Tables.pas` / `Z.AAC.Tables.inc`** — 规范表：窗、MDCT 旋转因子、Huffman 码表、scalefactor band、pow2/pow34 增益表
- **`Z.AAC.BitIO.pas`** — 位级读写器（支持查找、跳位、溢出检测）
- **`Z.AAC.Huffman.pas`** — AAC Huffman 码本 1..11、esc 码、符号位读写
- **`Z.AAC.Filterbank.pas`** — MDCT/IMDCT、长/短/起始/停止窗、合成与分析滤波器组
- **`Z.AAC.Decoder.pas`** — AAC-LC 解码器：section/scalefactor、TNS、MS/IS、PNS、脉冲、短窗/过渡窗、ADTS 帧解码
- **`Z.AAC.Encoder.pas`** — AAC-LC 编码器：分析滤波器组、量化、Huffman 自适应码本、二进制搜索帧预算、ADTS 输出
- **`Z.AAC.M4A.pas`** — 精简 ISO BMFF M4A 读写：ADTS ↔ M4A、`moov` 解析、`stsd/mp4a/esds`、`stts/stsc/stsz/stco/co64`
- **`Z.AAC.pas`** — 对外门面：PCM/ADTS/WAV/M4A 的 `TCore_Stream` 编解码、探测与转换，文件入口只是 `TCore_FileStream` 薄包装

宿主程序只需要 `uses Z.AAC.Types, Z.AAC;`（Delphi 不会通过门面自动重导出类型单元）。直接调用 M4A 底层接口时再 `uses Z.AAC.M4A;`。

## 门面 API

所有核心逻辑都在 `TCore_Stream` API 中：WAV、ADTS、M4A 的编码/解码/探测均有对应的流函数，不再存在只能走文件的编解码或探测 API。文件接口统一带 `File` 后缀，内部只负责 `TCore_FileStream.Create` 并转调同名流函数。

### `TCore_Stream` API（主接口）

流可以是任意 `TCore_Stream`（`TCore_MemoryStream`、`TCore_FileStream` 或自定义流），不创建临时文件。读操作统一从流位置 0 读取整个流；写操作先 `Position := 0; Size := 0` 截断目标流，再从 0 写入完整结果，因此流里原有的旧数据不会残留。

```pascal
{ 整块内存 / PCM 核心 }
AACEncodePcm(const aPcm: PSingle; aFrames, aSampleRate, aChannels,
  aBitrateKbps: Integer; aStream: TCore_Stream; out aError: string): Boolean;
AACDecodeStream(aData: PByte; aSize: Integer; out aInfo: TAACStreamInfo;
  out aSamples: TAACFloatArray; out aError: string): Boolean;

{ WAV }
AACProbeWavStream(aStream: TCore_Stream; out aInfo: TAACWavInfo;
  out aError: string): Boolean;
AACProbeWavSizeStream(aStream: TCore_Stream; out aInfo: TAACWavInfo;
  out aError: string): Boolean;
AACReadWavStream(aStream: TCore_Stream; var aPcm: array of Single;
  out aInfo: TAACWavInfo; out aError: string): Boolean;
AACWriteWavStream(aStream: TCore_Stream; const aPcm: array of Single;
  aSampleRate, aChannels: Integer; out aError: string): Boolean;

{ ADTS }
AACEncodeWavStream(aWavStream, aAdtsStream: TCore_Stream;
  aBitrateKbps: Integer; out aError: string): Boolean;
AACProbeAdtsStream(aStream: TCore_Stream; out aInfo: TAACStreamInfo;
  out aError: string): Boolean;
AACDecodeAdtsStream(aStream: TCore_Stream; out aInfo: TAACStreamInfo;
  out aSamples: TAACFloatArray; out aError: string): Boolean;
AACDecodeAdtsStreamToWav(aAdtsStream, aWavStream: TCore_Stream;
  out aPcmFrames: Int64; out aError: string): Boolean;
AACDecodeWavStream(aAdtsStream, aWavStream: TCore_Stream;
  out aPcmFrames: Int64; out aError: string): Boolean;
AACDecodeToPcmStream(aStream: TCore_Stream; out aPcm: TAACFloatArray;
  out aInfo: TAACStreamInfo; out aError: string): Boolean;

{ M4A }
AACM4AEncodePcm(const aPcm: PSingle; aFrames, aSampleRate, aChannels,
  aBitrateKbps: Integer; aStream: TCore_Stream; out aError: string): Boolean;
AACM4AEncodeWavStream(aWavStream, aM4AStream: TCore_Stream;
  aBitrateKbps: Integer; out aError: string): Boolean;
AACM4AProbeStream(aStream: TCore_Stream; out aInfo: TAACStreamInfo;
  out aError: string): Boolean;
AACM4ADecodeToPcm(aStream: TCore_Stream; out aSamples: TAACFloatArray;
  out aInfo: TAACStreamInfo; out aError: string): Boolean;
AACM4ADecodeStreamToWav(aM4AStream, aWavStream: TCore_Stream;
  out aPcmFrames: Int64; out aError: string): Boolean;
AACM4ADecodeWavStream(aM4AStream, aWavStream: TCore_Stream;
  out aPcmFrames: Int64; out aError: string): Boolean;
```

### 文件薄包装（File API）

文件接口全部是 `TCore_FileStream` 包装，内部不做任何直接文件读写：

```pascal
AACEncodeWavFile(const aWavFile, aAacFile: string;
  aBitrateKbps: Integer; out aError: string): Boolean;
AACDecodeWavFile(const aAacFile, aWavFile: string;
  out aPcmFrames: Int64; out aError: string): Boolean;
AACDecodeToPcmFile(const aAacFile: string; out aPcm: TAACFloatArray;
  out aInfo: TAACStreamInfo; out aError: string): Boolean;
AACProbeAdtsFile(const aFileName: string; out aInfo: TAACStreamInfo;
  out aError: string): Boolean;
AACReadWavFile(const aFileName: string; var aPcm: array of Single;
  out aInfo: TAACWavInfo; out aError: string): Boolean;
AACProbeWavSizeFile(const aFileName: string; out aInfo: TAACWavInfo;
  out aError: string): Boolean;
AACWriteWavFile(const aFileName: string; const aPcm: array of Single;
  aSampleRate, aChannels: Integer; out aError: string): Boolean;
AACM4AEncodeWavFile(const aWavFile, aM4AFile: string;
  aBitrateKbps: Integer; out aError: string): Boolean;
AACM4AProbeFile(const aM4AFile: string; out aInfo: TAACStreamInfo;
  out aError: string): Boolean;
AACM4ADecodeWavFile(const aM4AFile, aWavFile: string;
  out aPcmFrames: Int64; out aError: string): Boolean;
```

### M4A 底层接口（`Z.AAC.M4A.pas`）

```pascal
AACM4AWriteFromAdts(const aAdtsData: PByte; aAdtsSize: Integer;
  aOutput: TCore_Stream; out aError: string): Boolean;   // ADTS -> M4A
AACM4AExtractAdts(const aM4AData: PByte; aM4ASize: Integer;
  out aAdts: TBytes; out aInfo: TAACStreamInfo; out aError: string): Boolean;
AACM4AProbeData(const aM4AData: PByte; aM4ASize: Integer;
  out aInfo: TAACStreamInfo; out aError: string): Boolean;
```

约定：

- 输入/输出 PCM 为交错 `Single`，范围 `-1.0 .. 1.0`。
- `AACEncodePcm` 与 `AACM4AEncodePcm` 输出的第一帧都是编码器 priming 帧，解码结果从第 1024 个采样（每声道）开始与源对齐；解码总长度为 `FrameCount * 1024` 个采样（每声道）。
- WAV 输入支持 8/16/24/32-bit PCM 与 32-bit float，输出为 16-bit PCM WAV。
- 支持采样率：7350、8000、11025、12000、16000、22050、24000、32000、44100、48000、64000、88200、96000 Hz；支持 1 或 2 声道；码率 8..512 kbps。
- M4A 探测返回的 `TAACStreamInfo` 中：`TotalBytes` 为 M4A 容器文件字节数，`MinFrameBytes/MaxFrameBytes` 为 raw AAC access unit 字节数，`FrameCount` 为容器内 AAC 样本数，`HasCRC` 恒为 `False`。
- `AACM4AWriteFromAdts` / `AACM4AEncode*` 会截断输出流并重写；只读流或禁止改 `Size` 的自定义流会通过 `out aError` 返回错误。
- 所有错误通过 `out aError` 返回英文描述，不使用异常作为常规错误通道。

## M4A 容器实现说明

写出器生成标准 ISO BMFF 结构：`ftyp` + `mdat` + `moov`，`moov` 位于文件尾部（与 FFmpeg 默认非 faststart 布局一致）。

- `stsd` 中包含 `mp4a` 样本项与 `esds`（OTI `0x40` = MPEG-4 Audio，内含 AudioSpecificConfig；短 BER 长度）。
- `stts` 使用固定 1024 采样帧时长；每个 AAC 帧写为一个 chunk，`stsc` 为单条 `(1, 1, 1)`。
- `mdat` 支持 32 位 size；当负载超过 4 GB 边界时自动使用 64 位 largesize。
- `mvhd/tkhd/mdhd` 支持 version 0 与 version 1（当前写出 version 0）。
- 采样率大于 65535 Hz 时 `mp4a` sample entry 的 16.16 sampleRate 字段写 0，实际采样率由 ASC 携带。

读取器 `TM4AParser` 支持：

- `moov` 位于 `mdat` 之前或之后（普通与 faststart 布局）；
- `stco`（32 位 chunk offset）与 `co64`（64 位 chunk offset）；
- `stsc` 多条目、一个 chunk 包含多个样本、`stsz` 固定大小或逐样本大小；
- `esds` 短 BER 与长 BER 长度（FFmpeg 使用 `80 80 80 xx` 形式），以及 `wave` box 内嵌 `esds`；
- `mp4a` version 0 / version 1 sample entry；
- 仅接受 AAC-LC（object type 2）、mono/stereo、13 种标准采样率、`frameLengthFlag = 0`；
- 校验样本区间必须落在 `mdat` 内、`stsz` 样本数不超过 8184、`stsc` 映射样本数一致。

当前 M4A 写出不包含 `edts/elst` 与 `iTunSMPB` 等 gapless 元数据，因此外部播放器按容器时长显示时会包含 1024 个 priming 采样（例如 2.0 秒 44.1 kHz 音频显示约 2.043 秒）。读取外部带 `elst` 的 M4A 时解析器刻意忽略编辑列表，解码返回容器内全部样本；需要与 FFmpeg 裁剪后的解码输出对比时，调用方需跳过前 1024 个采样（每声道）。

## 编译

代码同时兼容 FPC（`-Mdelphi`）与 Delphi，源文件换行统一为 CRLF。路径均按相对路径示例，实际使用时把库目录加入编译器搜索路径即可。

### FPC（Windows / Linux / FreeBSD / 交叉编译）

在库目录下编译一个宿主程序（示例把中间文件放到独立目录）：

```text
fpc -Mdelphi -O2 -Fu. -Fi. -FUbuild -FEbuild your_app.pas
```

Windows 下 `fpc.exe` 位于 Lazarus 的 `fpc\3.2.2\bin\x86_64-win64\`。Linux/FreeBSD 下直接使用系统 `fpc`。本库没有 Windows API 或 POSIX 条件编译，相同的 Pascal 源码可直接用于 x86_64、i386、aarch64 目标。

### Delphi

在 Delphi IDE 中把库目录加入工程的全局搜索路径（不依赖 `.dproj` 里的路径设置），或使用命令行：

```text
dcc64   -B -CC -NSSystem -NSFileSystem -NSWinapi -U<库目录> -I<Delphi lib win64 release 目录> -E<输出目录> -N0<dcu 目录> your_app.pas
dcc32   -B -CC -NSSystem -NSFileSystem -NSWinapi -U<库目录> -I<Delphi lib win32 release 目录> -E<输出目录> -N0<dcu 目录> your_app.pas
dcclinux64 -B -CC -NSSystem -NSFileSystem -NSWinapi -U<库目录> -I<Delphi lib linux64 release 目录> --libpath:<Linux 链接库目录> -E<输出目录> -N0<dcu 目录> your_app.pas
```

Delphi 控制台程序需要 `{$APPTYPE CONSOLE}`（或命令行 `-CC`）才能重定向标准输出。

## 兼容性注意事项（重要）

在 Delphi 13 Linux64 上验证时发现两个平台差异，库已经按跨平台安全方式处理：

1. **Delphi Linux64 的 `LongWord` / `LongInt` 是 8 字节**（`Integer`、`Cardinal` 为 4 字节）。AAC 解码器的 PNS 伪随机序列必须严格按 32 位无符号回绕并按 32 位有符号解释，库内全部改用固定 4 字节的 `Cardinal` / `Integer`，不再使用 `LongWord` / `LongInt` 表示 32 位数据。WAV/ADTS/M4A 解析中的 32 位字段同理。
2. **Delphi 的 `string` 是 UnicodeString**。WAV 头与 M4A 的 fourcc/ASCII 标记不能直接 `ReadBuffer(tag[1], 4)` 或 `WriteBuffer(aTag[1], 4)`（那样会按 UTF-16 写入 `R#0I#0` 或写错字节），库内统一按字节逐个读写。

## 实测验证矩阵

M4A / TCore_Stream 回归测试 `m4atest.pas`（74 项检查）覆盖：

- M4A 内存流/文件往返：44.1 kHz stereo、48 kHz mono、96 kHz stereo、32 kHz stereo 的编码、探测、解码与 SNR 校验（SNR 47 ~ 66 dB）；
- 输出流预填充脏数据与非零位置后的截断重写；
- WAV `TCore_Stream` 写/探测/读往返与 ADTS 全 `TCore_Stream` 编解码链路；
- M4A 非法输入拒绝：空指针、垃圾字节、截断、缺 `moov`、坏 `mp4a` fourcc、不支持的 OTI、非 LC ASC、越界 `stco`；
- 手工构造的多 chunk / `co64` / `moov` 前置 / 64 位大 `mdat` fixture 的探测与解码；
- FFmpeg 生成的外部参考 M4A 反读：普通 `moov` 在尾、`moov` 前置 faststart、96 kHz stereo，与 FFmpeg 解码 f32 对比 SNR 135.64 ~ 136.64 dB；
- 自产 4 个 M4A 经 FFmpeg `ffprobe` 确认为 `aac / LC`、采样率/声道/时长正确，`ffmpeg -v error -f null -` 解码 0 错误；自产 44.1 kHz stereo M4A 经 FFmpeg 解码得到的 f32 与本库 16-bit WAV 回读对比 SNR 87.55 dB（受 16-bit 量化限制）。

旧版 47 项核心/ADTS 功能检查（不含需外部参考文件的 1 项）已在 FPC Win64 上复跑通过，覆盖 13 种采样率、9 档码率、边界信号、非法参数，以及 WAV 8/16/24/32-bit 与 32-bit float 文件读写门面（SNR 42.68 ~ 45.27 dB）；旧 API 签名保持不变。

M4A / TCore_Stream 实测结果（全量回归，库修改后全部重跑）：

- **Windows x64** — 编译器: FPC 3.2.2; 结果: 74 / 74 通过，参考 M4A SNR 135.64 dB
- **Windows x64** — 编译器: Delphi 13 (dcc64); 结果: 74 / 74 通过，参考 M4A SNR 136.14 dB
- **Windows x86** — 编译器: FPC 3.2.2（`ppcross386` 交叉编译，本机原生运行）; 结果: 74 / 74 通过，参考 M4A SNR 136.64 dB
- **Windows x86** — 编译器: Delphi 13 (dcc32); 结果: 74 / 74 通过，参考 M4A SNR 136.64 dB
- **Linux x64** — 编译器: FPC 3.2.2 原生; 结果: 74 / 74 通过，参考 M4A SNR 136.32 dB
- **Linux x64** — 编译器: Delphi 13 Linux64 原生; 结果: 74 / 74 通过，参考 M4A SNR 136.64 dB
- **Linux aarch64** — 编译器: FPC 3.2.2 交叉编译（`ppcrossa64` + `qemu-aarch64` 运行）; 结果: 74 / 74 通过，参考 M4A SNR 136.32 dB
- **FreeBSD x64** — 编译器: FPC 3.2.2 原生; 结果: 74 / 74 通过，参考 M4A SNR 136.32 dB

说明：Linux aarch64 一列为交叉编译后在 Debian 13.5 的 `qemu-user` 用户态模拟中实测；Windows x86 FPC 一列为在 Debian 上用 FPC 交叉编译到 PE32，再复制回 Windows 本机原生运行。FFmpeg 参考 M4A 与解码结果由 FFmpeg 9.0.2 生成。

## 已知限制

- **编码器**：仅使用 ONLY_LONG 长窗 + sine 窗、单一全局 scalefactor、码本 1..11 自适应选择、按目标帧预算二分搜索；未实现短窗/过渡窗、MS/IS 联合立体声、PNS、TNS、脉冲编码。自编码码流可被 FFmpeg 正常解码，重建 SNR 约 60 ~ 73 dB。
- **无 FIL / 无 gapless 元数据**：ADTS 与 M4A 编码输出都不包含编辑列表或 iTunSMPB，第一帧 priming 延迟由调用方在播放/拼接时自行裁剪（解码器保留全部 1024 对齐采样）。
- **M4A 写出布局**：`moov` 固定写在文件尾部，暂不提供 faststart 重排；读取端已支持 `moov` 前置和多种外部封装形式。不写入音轨名、封面、章节等元数据。
- **声道数**：仅支持 ADTS 声道配置 1 与 2（mono / stereo）；不支持 PCE、5.1 等。
- **解码器**：支持 AAC-LC 常规工具集（含 PNS、TNS、MS/IS、短窗与过渡窗），对 FFmpeg 生成的参考流整文件 SNR 约 135+ dB，与参考实现达到数值级一致；不支持 HE-AAC/SBR/PS、AAC-LD/ELD、SSR、LTP。
- **性能**：解码/编码全部为纯 Pascal 标量实现，未做 SIMD 汇编优化。

## 相关 Demo

Lazarus + FPC 的 UI Demo 位于 `<demos>\aac_demo`，包含：

- `_996_AAC_HelloWorld`：内存内音调编码→解码→SNR 测量（支持切换 44100/48000/32000 Hz）
- `_997_AAC_Encode`：读取同目录 `_input.wav`，多码率编码并回解校验 SNR
- `_998_AAC_Decode`：探测 ADTS 码流并解码为 WAV，报告时长/峰值/RMS
- `_999_AAC_Probe`：逐帧解析 ADTS 头，输出完整帧表报告 `_report.txt`，并做解码电平分析

四个 Demo 均使用 `.lfm + .pas` 可视化窗体设计，`.lpi` 全部使用相对路径，Windows 可执行文件由 `lazbuild` 生成在 `<demos>\aac_demo\Binary`，所有启动/输出/日志/截图文件都按 exe 前缀命名并放在 exe 同目录。各 Demo 的 `--selftest`、`--shot`、`--dumpui` 无头自检开关与 `<demos>\MP3_Demo` 保持一致。