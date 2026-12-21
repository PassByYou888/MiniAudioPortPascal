# Z.MP3 - MPEG-1 Layer III encoder and decoder

Pure Pascal, no external libraries. Optional hand written assembler kernels can
be linked in on x86 and x86-64 (see "Assembler acceleration" below); every other
target compiles the same sources and runs the Pascal loops. One directory holds
the whole codec plus a thin facade that turns WAV files into MP3 files and back. Written
for FPC 3.2.x (`-Mdelphi`) and Delphi 12/13 (37.0); the same sources build on
Windows, Linux, macOS and FreeBSD.

This is an encoder and a decoder only. Playback, resampling, ID3 tags and
playlists are out of scope.

## Engineering knowledge in one page

Read this before changing anything; each line points at the section that argues
it, and most of them cost a day to learn.

- The facade in `Z.MP3.pas` is the contract. Everything below it is free to
  change, but `MP3_LIBRARY_VERSION` moves whenever the bit stream does - 1.5 did.
- Bit exactness against an independent decoder is the gate. The conformance run
  decodes the same streams with ffmpeg's MPEG-1 decoder and judges
  `rmsd <= -46 dBFS` and `maxd <= 2000`: 30/30 cases, every row 1 LSB.
- The encoder sends 574 of 576 MDCT lines per granule,
  `MP3_ENC_TOP_LINES_ZERO = 2`. It costs 76 Hz of band edge and buys the entire
  conformance margin. The constant's comment carries the measurement that
  produced it; the cause is still unknown and the code says so rather than
  pretending otherwise.
- `TMP3SimdInfo.Sse2` answers "can this CPU run the kernels"; `AsmLinked`
  answers "is the object inside this binary". Two questions, two fields, names
  unchanged because every caller reads them.
- Hot paths allocate nothing; the trace switches in `Z.MP3.Types` are the only
  cost when they are off.
- The assembler layer is one flat directory: template, generated `.s`, `.obj`
  and both build scripts sit next to the units. `build_obj.ps1 -Clean` and
  `build_obj.sh --clean` must leave the template and nothing else - that used to
  be a silent no-op, and is now the first thing the script is tested on.
- Both link channels must keep working: FPC inline assembly and the external
  object, or a target quietly loses the fast path.
- A demo built with `CreateNew` shows no window, keeps the process alive after
  the last form closes, and has `Font.Size = 0` until something sets it. All
  three bit at once; `DemoScaleUi` in `Mp3DemoCommon` is the single place that
  knows about them.
- Body text is 12 pt everywhere: the layout is written at 9 pt and scaled by one
  ratio, parent first, so anchors expand with the form instead of sliding out of
  it.
- A window started from an automation shell lands in another window station and
  never paints. The same exe started through a scheduled task created with `/it`
  lands on the user's desktop and can be driven through the accessibility layer.
- Evidence: `temp/matrix/<target>/*.log` for the build matrix, `temp/conform`
  for the conformance working files (safe to delete), `Binary/*.selftest.log`
  next to each demo for the self tests.

## Units

- **`Z.MP3.Types.pas`** — shared types, result codes, the trace switches
- **`Z.MP3.Tables.pas` + `Z.MP3.Tables.inc`** — scalefactor bands, Huffman tables, synthesis windows
- **`Z.MP3.BitWriter.pas`** — MSB first bit writer used by the encoder
- **`Z.MP3.Huffman.pas`** — Huffman code tables and the encoder side codebook search
- **`Z.MP3.Filterbank.pas`** — polyphase analysis, MDCT, alias reduction, IMDCT, synthesis
- **`Z.MP3.Encoder.pas`** — granule loop, quantisation, side info, frame assembly
- **`Z.MP3.Decoder.pas`** — frame parsing, requantisation, stereo processing, synthesis
- **`Z.MP3.Simd.pas`** — optional SSE2 kernels for x86 and x86-64, inline or as a linked object, plus the runtime switch
- **`Z.MP3.Simd.Obj.inc`** — generated: which external objects exist on this machine, empty by default
- **`Z.MP3.pas`** — facade: WAV in, MP3 out, MP3 in, WAV out

The facade is the only unit an application normally needs. `Z.MP3.Types` and
the trace variables are useful when something has to be diagnosed.

## Facade API

```pascal
uses Z.MP3, Z.Core;

// TCore_Stream primary API
MP3ProbeWavStream(wavStream, info, err);        // rate, channels, frames, bit depth
MP3ProbeWavSizeStream(wavStream, info, err);    // same, explicit size probe name
MP3ReadWavStream(wavStream, pcm, info, err);    // whole stream into float32
MP3WriteWavStream(wavStream, pcm, rate, channels, err);
MP3EncodeWavStream(wavStream, mp3Stream, 128, err);
MP3EncodePcm(pcm, frames, rate, channels, kbps, mp3Stream, err);  // float32 in memory
MP3DecodeToWavStream(mp3Stream, wavStream, err);
MP3ProbeMp3Stream(mp3Stream, info, err);

// File helpers: thin TCore_FileStream wrappers around the stream API
MP3EncodeWavFile('in.wav', 'out.mp3', 128, err);   // CBR, rate taken from the WAV
MP3DecodeToWavFile('out.mp3', 'back.wav', err);    // 16 bit PCM WAV out
MP3ProbeWavSizeFile('in.wav', info, err);
MP3ProbeMp3File('out.mp3', info, err);
MP3ReadWavFile('in.wav', pcm, info, err);
MP3WriteWavFile('out.wav', pcm, rate, channels, err);
```

Supported input: WAV, 8/16/24/32 bit PCM or IEEE float, 32/44.1/48 kHz, mono or
stereo. Supported output: MPEG-1 Layer III, CBR 32..320 kbps, no ID3, no Xing
header (`WriteInfoFrame` in `TMP3EncoderConfig` can add one).

## Building

Every unit starts with

```pascal
{$DEFINE FPC_DELPHI_MODE}
{$I ..\Z.Define.inc}
{$POINTERMATH ON}
{$R-}{$Q-}
```

`{$POINTERMATH ON}` is required by Delphi, which refuses `PByte[i]`; FPC accepts
it silently. `{$R-}{$Q-}` turns off range and overflow checking, matching the FPC
default this codec was tuned on. With checking on, Delphi raises `ERangeError`
inside the quantiser on the very first real frame; with checking off it does not,
which is the evidence that every narrowing conversion in the codec stays inside
its range by construction rather than by luck.

FPC, from the directory that holds the units:

```
fpc -Mdelphi -Fu. -FU<units> -o<exe> <program>.dpr
```

The test programs need `-Fi.` as well, because `Z.MP3.Types.pas` pulls in
`..\Z.Define.inc` and the compiler resolves includes against the unit
directory. Run from the library root:

```
fpc -Mdelphi -Fu. -Fi. -FU..\temp\dcu -o..\temp\bin\t.exe ..\test\smoke\mp3_api_smoke.dpr
```

Delphi 37 command line (Win64), library and test programs alike:

```
dcc64 -B -NSSystem -U"<lib>;<delphi>\lib\win64\release" -I"<lib>" ^
      -NU<units> -E<bin> <program>.dpr
```

`-NSSystem` is not optional: since Delphi 12 the RTL units are named
`System.SysUtils` and friends, and without the namespace mapping the compiler
cannot find `SysUtils` at all. `-U` and `-I` must receive the library path
first, otherwise the stale `.dcu` files next to the sources win.

A Win64 build also links the SSE2 object described under Assembler acceleration,
without any change to the command line: the unit resolves it relative to its own
directory, so `mp3_sse2_win64.obj` travels with the library. If the object
was never built on that machine the gate stays closed and the build is plain
Pascal, still without a change to the command line.

Sources in this tree are stored with CRLF line endings, which both compilers and
git handle without surprises; the Unix ports compile them unchanged.

One portability rule the 32 bit compilers enforce: FPC on an i386 target cannot
use a 64 bit variable as a counted for loop counter and stops with Ordinal expression
expected, while the same source compiles on x64, on aarch64 and under Delphi.
The sample loops in the WAV reader and writer are therefore while loops over an
explicit bound, which every compiler in the matrix accepts and which produces the
same numbers.

### Compilers this has been built and run with

The library is Pascal only. The SSE2 kernel is selected by conditional
compilation, and a compiler that cannot take it builds the plain loops instead,
so no target needs a different command line. Same sources, eleven test programs,
numbers identical to the digit between them:

- **x86_64-win64** — Compiler: FPC 3.2.2; Builds: yes; Tests: 11/11 PASS
- **Win32** — Compiler: Delphi 37 dcc32; Builds: yes; Tests: 11/11 PASS
- **Win64** — Compiler: Delphi 37 dcc64; Builds: yes; Tests: 11/11 PASS
- **Windows ARM64EC** — Compiler: Delphi 37 dccarm64ec; Builds: yes; Tests: 11/11 build, not run
- **x86_64-linux** — Compiler: FPC 3.2.2; Builds: yes; Tests: platform and codec PASS
- **x86_64-linux** — Compiler: Delphi 37 dcclinux64; Builds: 11/11 compile; Tests: link needs a Linux SDK
- **x86_64-darwin** — Compiler: FPC 3.2.0; Builds: yes; Tests: codec PASS
- **arm64-darwin** — Compiler: Delphi 37 dccosxarm64; Builds: 11/11 compile; Tests: link needs the Apple SDK
- **arm64-android** — Compiler: Delphi 37 dccaarm64; Builds: 11/11 compile; Tests: no ldandroid.exe on this box
- **aarch64 FPC, FPC i386, FreeBSD** — Compiler: -; Builds: not run; Tests: no toolchain or qemu on the build machines

`test\build_matrix.ps1` reproduces the whole table:

```
.\build_matrix.ps1 -Target all -Run        # every target above, with the tests it can run
.\build_matrix.ps1 -Target linux64         # one target, build only
.\build_matrix.ps1 -Target dcc32 -Run -Test mp3_api_chaos
```

It builds into `..\temp\matrix\<target>\`, never into the library directory, and
it fails the run when a build reports a compiler error. A link stage failure on
a cross target is reported as "compiled, no SDK to link" and is not counted as a
source problem: every unit went through the compiler, the linker has no libc or
libSystem to resolve against on this machine. `winarm64ec` is the exception and
links fully, because Windows carries its own libraries; there is no ARM64
hardware here to execute the result.

Which of those rows has actually executed is worth stating without rounding. The
three Windows rows run the whole suite on this machine. The Linux and macOS rows
that say PASS were run on those machines, with the library as it stood then; the
1.5 change - the two top MDCT lines - alters the encoder output, and after it only
Windows binaries have been executed. Every other target has been rebuilt and
recompiled from the 1.5 sources, not rerun. On the decoder side one piece of
evidence does cross the boundary: the conformance script pairs this decoder against
the decode that ffmpeg produces from the same streams, which is an independent
implementation on a different code path - but still the same CPU.

mp3_tone_snr_test is the sharpest of the three Windows builds to compare,
because it prints every figure: 72.52 / 71.79 / 69.20 / 69.69 / 67.04 / 70.39 /
68.88 dB for the seven tones, 69.69 dB and -240.0 dBFS for the isolation row,
48482 bytes and 5.27 dB for the noise row, the same from dcc32, dcc64 and
FPC x64.

The dcc32 build needed five fixes that the 64 bit builds had hidden. All five
are in the test harness, not in the library:

- Delphi makes a console program only when APPTYPE CONSOLE is defined. Without
  it a dcc32 build is a GUI process: it runs, returns 0, and every WriteLn goes
  nowhere. Every test program now carries the directive, and FPC accepts it too.
- SizeInt is not visible in a dcc32 build of the smoke test; NativeInt is the
  type that exists in both compilers.
- BoolToStr with two custom strings is an FPC extension. The platform test now
  builds its own marker string.
- The FPC version macro is an FPC-only include; Delphi stops with file not
  found. That banner line is conditional and prints CompilerVersion on Delphi.
- GetTickCount64 is imported from kernel32 directly instead of pulling in the
  Windows unit, which Delphi spells Winapi.Windows and FPC spells Windows, and
  which on FPC also shadows SysUtils.GetEnvironmentVariable with a PChar
  overload the rest of the test does not use.

### What the cross targets found

Adding dcclinux64, dccosxarm64 and dccarm64ec to the matrix turned up six
things that a Win64-only build can never see. Two were in the library, the rest
in a test or in the toolchain itself:

- The object file link directive is spelled differently by the two compilers.
  FPC takes `{$L file}`, Delphi wants `{$LINK file}`. dcc64 quietly accepts both,
  which is why this survived until a Linux cross build; dcclinux64 and
  dccosxarm64 stop with `E1030 Invalid compiler directive: '$L'`. The unit now
  emits the FPC form inside the FPC gate and the Delphi form otherwise.
- The text of a `{ ... }` comment is not inert. A comment that quotes the
  directive, written while documenting the point above, was executed by the
  compiler as a real directive and produced `File not found: 'file.OBJ'` from a
  comment - spelled out in words now.
- Two directives on one line and the `$L` filename parser loses track of where
  the name ends (`Declaration expected but ',' found`). One directive per line.
- Delphi's POSIX targets declare an external against a shared object name, while
  these kernels are plain relocatable objects, and the declaration text dcc64
  accepts is not accepted there. dcclinux64 and dccosxarm64 therefore keep the
  Pascal kernels: `MP3_SIMD_OBJ_ACTIVE` requires MSWINDOWS for a Delphi build.
  FPC keeps the ELF and Mach-O objects. A shared object build of the kernels
  would close the gap; nothing else does.
- `GetMemoryManagerState` is Windows only in the Delphi RTL, and POSIX has no
  equivalent that counts bytes in use. The chaos test's three leak checks now go
  through `CheckNoLeak`, which reports "skipped: no heap counters on this RTL" on
  those targets instead of failing to compile.
- Two compiler names are easy to get wrong: `dccaarm64` is the **Android**
  compiler (it stops with `Bad unit format: expected Android(ARM64)` if pointed
  at `lib\winarm64ec`), and Windows ARM64 is **ARM64EC**:
  `bin64\dccarm64ec.exe` against `lib\winarm64ec\release`. There is no
  `lib\winarm64` directory. Android also has no `ldandroid.exe` installed here,
  so Android stops at the link stage after compiling cleanly.

What this does and does not prove: the sources compile for every target in the
table, and on the three Windows x86/x64 toolchains the eleven tests run and agree
to the last digit. Nothing in this repository has **executed** on ARM64, Linux
or macOS after the changes in this section - the ARM64EC executables are built
but there is no ARM64 machine to run them on, and the ELF and Mach-O links need
SDKs that are not installed. Those three rows are compile evidence, not runtime
evidence, and one line in the platform test prints the build identity so a run
on real hardware is self-reporting when it happens.
The demos in the sibling `_990*` projects use their own copy of these units in
`_990_MP3_Shared\lib`, so they build without touching a global search path. That
copy carries `Z.MP3.Simd.Obj.inc` and `mp3_sse2_win64.obj` as well, which is what keeps the
Win64 demos on the fast path.

## Assembler acceleration

`Z.MP3.Simd.pas` holds three SSE2 kernels in two interchangeable forms:

- **inline assembler**, written in the same style as the H.264 and H.265 trees.
  FPC compiles this on any x86 or x86-64 target; Delphi compiles it on Win32
  only, because dcc64 has no inline assembler at all.
- **an external object**, assembled ahead of time by `build_obj.ps1` (Windows)
  or `build_obj.sh` (Linux, macOS) and linked in with the L
  directive. This is how a Delphi Win64 build gets the same kernels, and it is
  also how an FPC build can be switched to the object form for an A/B run.

The two forms are the same instruction stream, so they are bit identical, and
the test program checks that (`-dMP3_SIMD_FORCE_OBJ` builds the object form on
FPC and compares it against the inline one sample by sample).

- **`MP3SimdSynthesisMatrix`** — Work: 64 x 32 matrixing, four lanes added then folded; Called from: `MP3SynthesisBlock`
- **`MP3SimdSynthesisFold`** — Work: 512 tap window and fold, 32 outputs, divide by 32; Called from: `MP3SynthesisBlock`
- **`MP3SimdSynthTaps`** — Work: 15 groups of 8 taps, four lanes, in place; Called from: `mp3d_synth`, the loop a decode actually spends its time in

Every wrapper returns `True` when the assembler did the work and the caller must
skip its Pascal loop, `False` when this build or this switch says no. The Pascal
loops stay in the binary, so a kernel can be left out, turned off at run time, or
compared against, without a rebuild.

### Which targets get a kernel

The gate is decided by the CPU family and the compiler, never by the operating
system alone. That is the whole rule, and it is what makes the same unit build
on a phone, on a Mac and on a 32 bit Windows box:

- **32 bit x86, FPC i386 or Delphi dcc32, any system** — Gate: `MP3_SIMD_X86`; Kernel: yes, `register` convention, SSE2, inline
- **64 bit x86, FPC, any system (Windows, Linux, macOS, FreeBSD)** — Gate: `MP3_SIMD_X64`; Kernel: yes, inline assembler, SSE2
- **64 bit x86, Delphi dcc64, any system** — Gate: `MP3_SIMD_OBJ_ACTIVE`; Kernel: yes, external object, SSE2, same kernels
- **64 bit x86, FPC with `-dMP3_SIMD_FORCE_OBJ`** — Gate: `MP3_SIMD_OBJ_ACTIVE`; Kernel: yes, external object instead of inline
- **AArch64 or ARM, any system, including iOS and Android** — Gate: none; Kernel: no, the unit compiles and runs as pure Pascal
- **anything else: PowerPC, RISC-V, 32 bit Linux without FPC i386** — Gate: none; Kernel: no, same Pascal path

Why 32 bit is allowed on every system while 64 bit needs a separate body: for a
32 bit build both compilers pass the first three parameters of a `register`
routine in `eax`, `edx`, `ecx`, so one kernel serves dcc32 and fpc i386 on any
platform. For 64 bit there are two ABIs in play, Windows passing arguments in
`rcx, rdx, r8` and System V passing them in `rdi, rsi, rdx`, so the kernel starts
with a four instruction prologue that normalises both into `rcx, rdx, r8`. Only
caller saved registers are touched, which is what makes `nostackframe` legal on
either ABI.

Three build level details make "compiles everywhere" a fact rather than a hope.
All three were found by building the unit on a target that does not have them:

- The Intel assembler mode directive only exists on the x86 family and is a hard
  error on AArch64, so it sits inside the gate instead of at the top of the file.
- The x64 kernels take their first three arguments from `rcx, rdx, r8` on
  Windows but from `rdi, rsi, rdx` under the System V ABI. The prologue described
  above normalises them, so one kernel body serves Windows, Linux, macOS and
  FreeBSD, and only caller saved registers are touched.
- `mulps` and `addps` with a memory operand demand 16 byte alignment while these
  tables are `Single` arrays with 4 byte alignment, so every operand is loaded
  with `movups` first; a `movaps` here faults on Win32 the moment the tables
  happen to be misaligned.

A gate that somehow reaches a CPU which cannot assemble it, for example because
a build script force defines `MP3_SIMD_X86` on ARM, is dropped instead of
failing inside the assembler. The build still compiles, still runs on the Pascal
loops, and says so through one constant. Object gates follow the same rule, but
each format is crossed with its own system first: a Linux build carrying the
Linux object gate onto AArch64 is a mistake and is reported, while the Win64
gate sitting in the same file is simply not this system's business and stays
silent. The constants are:

```pascal
MP3_SIMD_COMPILER        // 'fpc' or 'delphi'
MP3_SIMD_CPU             // 'x86', 'x64', 'arm', 'arm64' or 'other'
MP3_SIMD_BUILD_TARGET    // 'x86-sse2', 'x64-sse2', 'x64-sse2-obj' or 'pascal'
MP3_SIMD_KERNELS_COMPILED// True when a kernel is in this binary
MP3_SIMD_OBJ_LINKED      // True when those kernels came from the object file
MP3_SIMD_GATE_REFUSED    // True when a gate was dropped: wrong CPU, no kernel
```

These are compile time constants decided by the same conditionals as the gates,
so they cannot disagree with the binary. A build script or a startup check can
assert `not MP3_SIMD_GATE_REFUSED`, and `mp3_simd_test` does exactly that: it
compares the constants against the runtime record and fails if they drift.

### The external object path

```
mp3_sse2_x64.s.in         the three kernels, one source for all three formats
mp3_sse2_win64.s          generated from it in COFF shape, assembled by build_obj.ps1
build_obj.ps1             Windows: assembles COFF with the GNU as that ships by FPC
build_obj.sh              Linux, macOS: assembles ELF with as, Mach-O with clang
mp3_sse2_win64.obj        COFF x86-64   (Delphi dcc64, FPC win64)
mp3_sse2_linux64.obj      ELF x86-64    (FPC Linux)
mp3_sse2_macos64.obj      Mach-O x86-64 (FPC macOS)
Z.MP3.Simd.Obj.inc        generated: which of the three objects exist on this machine
```

The layout is the one the H.264 and H.265 trees use: source, object and build
script sit in the library directory beside the units, with no asm, gen or obj
subdirectory, and every object carries the `.obj` extension whatever format it
is inside.

The unit never references an object that is not on disk, which is the only way
this stays safe across a mixed fleet of build machines. The build script
assembles, verifies that the object really carries the three symbols and that
its machine field is 0x8664, and only then rewrites `Z.MP3.Simd.Obj.inc` with
the matching gate. Delete the objects, run the script again, and the unit is
back to inline assembler or pure Pascal with no source change:

```
pwsh -File build_obj.ps1              # Windows, rebuild the COFF object
sh build_obj.sh                       # Linux or macOS, object for that host
sh build_obj.sh --clean               # drop the object and close every gate
```

The three formats exist because the three linkers disagree about more than the
section name: Mach-O decorates every symbol with a leading underscore, which is
why the Darwin branch of the unit declares `_mp3_simd_synth_matrix` and the
others declare it bare. ELF and COFF need no decoration.

One rule holds for all of them: the object path is x86-64 only. A 32 bit build
never links an object, because both 32 bit compilers already have the inline
form; an ARM, AArch64 or iOS build never links one either, because the file
would be machine code for the wrong CPU. The gate checks the format, the
operating system and the CPU before the L directive is even seen by the linker,
so a missing or foreign object degrades to Pascal instead of failing the build.

The include and the objects travel as a pair. `Z.MP3.Simd.Obj.inc` is what opens
a gate, the object beside it is what the gate links, and the build script is the
only thing that writes either, so the two cannot drift while they are copied
together. If a
tree is assembled by hand, run the script once on that machine; `--clean` closes
every gate again and leaves a library that compiles everywhere as inline
assembler or Pascal. An FPC build never needs the objects: the L directive sits
inside the object gate, so plain `fpc` compiles the same tree with the object absent
entirely. Only a Delphi x64 build with a stale include would notice a missing
object, and the script is what regenerates that include.

Two things about the scripts are worth writing down because both were found by
testing them rather than by reading them. The `-Clean` branch of the PowerShell
script used to delete nothing at all: `Get-ChildItem -Include` needs `-Recurse` or
a wildcard in the path, and without either it matches no file while the script
still rewrites the include and reports a clean tree - a library that claims no
object while the object sits next to it. It now filters the directory itself, and
`-Clean` followed by a plain run reproduces the object byte for byte. The POSIX
twin has no Linux host here to run on, so it was exercised against a stub
assembler and a stub `nm` on a real shell: it produced `mp3_sse2_linux64.s`, which
differs from the Windows source only by the three System V argument-shuffle blocks,
and it opened exactly one gate. What is still unproven is the one line the stub
replaces - `as --64` on a real GNU assembler.

### The switch

The master switch defaults to off. A binary that contains the kernels still
produces exactly the audio it produced before until the application asks for
them, which keeps an A/B comparison honest:

```pascal
uses Z.MP3;

MP3SimdAvailable;            // kernels linked in and the CPU has SSE2
MP3SetSimdEnabled(True);     // what a check box calls
MP3SimdStatus;               // one line for a status bar or a log
```

Per kernel control, if an application wants it:

```pascal
uses Z.MP3.Simd;

MP3SIMD_Init;              // probe the CPU once, idempotent, cheap
MP3SIMD_SetEnabled(True);  // master switch, sets matrix and fold as well
MP3SIMD_Info;              // AsmLinked, Sse2, Matrix, Fold, Active, Target
MP3SIMD_Summary;           // 'target=x64-sse2 linked=True sse2=True state=on'
```

Two environment variables allow an A/B run without rebuilding: `MP3_SIMD=1`
enables after init, `MP3_SIMD_FORCE_PASCAL=1` refuses even on a capable CPU.
`-dMP3_NO_ASM` (FPC) or `-DMP3_NO_ASM` compiles the kernels out of the binary.

The demos `_990`, `_992` and `_993` show the switch as a check box that is
checked when `MP3SimdAvailable` and disabled otherwise.

### Measured speed

20 s mono 128 kbps, 882432 frames, single run, one machine per row:

- **Windows 11 x64** — Compiler: fpc 3.2.2; Target: x64-sse2; Pascal: 130.4 ms; Assembler: 62.8 ms; Speed up: 2.08x
- **Windows 11 x64** — Compiler: fpc 3.2.2; Target: x64-sse2-obj; Pascal: 104.5 ms; Assembler: 59.2 ms; Speed up: 1.77x
- **Windows 11 x64** — Compiler: Delphi 37 dcc64; Target: x64-sse2-obj; Pascal: 137.4 ms; Assembler: 88.0 ms; Speed up: 1.56x
- **Windows 11 x86** — Compiler: Delphi 37 dcc32; Target: x86-sse2; Pascal: 115.8 ms; Assembler: 66.4 ms; Speed up: 1.74x
- **FreeBSD 15.1 x64** — Compiler: fpc 3.2.3; Target: x64-sse2; Pascal: 76.9 ms; Assembler: 42.3 ms; Speed up: 1.82x
- **macOS x64** — Compiler: fpc 3.2.0; Target: x64-sse2; Pascal: 89.2 ms; Assembler: 46.4 ms; Speed up: 1.92x
- **macOS x64** — Compiler: fpc 3.2.0; Target: x64-sse2-obj; Pascal: 89.1 ms; Assembler: 46.4 ms; Speed up: 1.92x
- **Ubuntu 22.04 x64** — Compiler: fpc 3.2.2; Target: x64-sse2; Pascal: 66.8 ms; Assembler: 44.7 ms; Speed up: 1.49x
- **Debian 13 i386 under qemu-user** — Compiler: fpc 3.2.2; Target: x86-sse2; Pascal: 3050.8 ms; Assembler: 1302.9 ms; Speed up: 2.34x (emulated)
- **Debian 13 aarch64 under qemu-user** — Compiler: fpc 3.2.2; Target: pascal; Pascal: 517.4 ms; Assembler: -; Speed up: no kernel

Delphi Win64 was the one target that had no kernel at all before the object path
existed. It now decodes at 1.5x to 1.8x depending on machine load, in the same
range as the FPC build on the same box.

The object form is not slower than the inline form anywhere: on Windows, macOS
and Linux the two were built from the same source and compared sample by sample,
`differing 0`, and the timings above differ only by run to run noise.

The milliseconds are informational and depend on the machine; the parity
figures below do not.

### Parity

`mp3_simd_test` decodes the same 20 s file twice, once on each path, and compares
every sample. On all six kernel targets (dcc32, fpc i386 and fpc x64 on Windows, Linux,
macOS and FreeBSD) the result is `0 differing, 0 LSB`, that is bit identical: the tap kernel keeps the scalar order of operations in
every lane, so it reproduces the Pascal sums exactly rather than approximately.

The matrix and fold kernels do change the summation order, so they are held to
`1.2E-007` absolute, the last bit of a float32, over 2000 random blocks. They
serve the independent reference filterbank in `Z.MP3.Filterbank`, not the
decoder, which is also why they speed a decode up by 3% and the tap kernel by
80% to 120%.

The two 32 bit builds mix SSE with x87 code, so about 42% of the float samples
differ in the last mantissa bit, on dcc32 and on fpc i386 alike. The int16 output
is still identical, `0 LSB` maximum difference, which is what a listener has.
Every 64 bit build is exact in both representations.

### Regression with the kernels in the binary

chaos 245/245, smoke 138/138 and stability 25/25 pass with the switch off, which
is the default, and again with `MP3_SIMD=1`, on Windows x64, Windows x86
(Delphi), Linux x64 and Debian aarch64. chaos and smoke were also re-run with
the kernel active on macOS x64 and FreeBSD x64, 245/245 and 138/138 each. The
golden encode stays 16717 bytes with
FNV-1a `$4FE469C3` on every one of them, so enabling the kernels cannot move the
bit stream, only the decode time.

A pure Pascal build (`-dMP3_NO_ASM`) runs the same 12 checks and reports
`target=pascal linked=False`, which is the shape every non-x86 target reports.
## Alias reduction in the encoder

Layer III requires the decoder to rotate the eight coefficients on each side of
every subband boundary before the IMDCT (`mp3_l3_antialias`, the cs/ca
butterflies). An encoder that hands the decoder raw MDCT coefficients therefore
does not get that rotation undone: it gets it added. The usual place to pay for
it is the polyphase filterbank, where the analysis bank produces the mirror
images that the rotation is meant to cancel. This one produced no such images,
so the rotation was pure error, largest exactly where a tone sits near a band
edge and smallest in the middle of a band.

`TMP3Encoder.ApplyAliasInverse` fixes it by applying the transpose of that
rotation to the granule after the MDCT and before quantisation, with the same
coefficient table the decoder uses, over the same 31 boundaries:

```
up' = up * cs + dn * ca          cs = mp3_g_aa[0 + i]
dn' = dn * cs - up * ca          ca = mp3_g_aa[8 + i]
```

Both matrices are applied to coefficients that are still unquantised, so the
pair cancels exactly rather than approximately. Single tones at 320 kbps, least
squares fit against the decoded output, before and after:

- **300 Hz** — Before: 57.88 dB; After: 72.52 dB
- **440 Hz** — Before: 33.74 dB; After: 71.79 dB
- **600 Hz (band 0 upper edge)** — Before: 9.13 dB; After: 69.20 dB
- **1000 Hz** — Before: 49.97 dB; After: 69.69 dB
- **2000 Hz (band 2 upper edge)** — Before: 7.19 dB; After: 67.04 dB
- **2500 Hz** — Before: 35.90 dB; After: 70.39 dB
- **5000 Hz** — Before: 20.30 dB; After: 68.88 dB

The same effect on the three partial signal `_995` uses: 26.24 dB before at
every rate, 56.24 dB at 64 kbps and 67.35 dB at 160 and 320 kbps after. The
2 kHz case also loses its amplitude error: peak 0.5000 came back as 0.6944 and a
correlation of 0.902 before, 0.5005 and 1.00000 after.

The cost is 496 multiply-adds per granule. The 60 s stress encode runs 13.3x
realtime against 14.3x before, but run to run spread on that machine is 12.3x to
13.8x, so the step is inside the noise of the measurement rather than a real
slowdown.

This is now a tested property, not a claim. `mp3_encode_test` grades every tone
case against a 55 dB floor and exits non zero below it; removing the call makes
six of them fail, the 2 kHz case at 7.00 dB. `mp3_tone_snr_test` is the sharper
instrument, because it walks the seven frequencies above one at a time and
measures each against its own sinusoid instead of sharing one table: every
point sits at 67 to 72 dB against a 60 dB floor, and the two band edges are
the points that move first if this step ever regresses.

The streams were also checked against a decoder that is not this library:
`afconvert` on macOS 10.13.6 (CoreAudio) turned five of the encoder test files
into 16 bit WAV, and the samples agree with this decoder's own output at
correlation 1.000000 and 87 to 92 dB, the residue being the 16 bit rounding of
the comparison, not a decoding difference. Five files is not a conformance
suite, but it does mean the alias handling is the one the standard describes
rather than a local convention that only this decoder understands.

## Frames the encoder used to drop

`FIs` is a `[0..1, 0..1, 0..575]` array, one 576 coefficient block per channel
and granule, and a count1 quad always covers four coefficients. When a granule
ends with `big_values = 287` the count1 region starts at 574, so its single quad
reaches 576 and 577 - which are not the end of the block, they are the first two
coefficients of the next granule in the same array. The planner read them while
that next granule still held the previous frame's values; the emitter read them
after the next granule had been planned and rewritten. Whenever one of the two
values was nonzero the emitter wrote sign bits the plan had not counted, the
frame's own consistency check (`dataW.BitPos <> totalBits`) fired, and the frame
was thrown away. Nothing was reported: the file simply came out short, and
`MP3EncodePcm` still returned success.

It needs `2 * big_values mod 4 = 2`, which sparse material such as tones almost
never produces and broadband noise hits constantly. Three seconds of white
noise at 128 kbps mono came out at 13791 bytes instead of 48482 - 33 frames
where 116 were due, 32 audio frames out of 115 plus the info frame, the rest
silently missing - and the decoded result has holes in it, which is why the
noise figure in the encode test looked worse than the bitrate allows.

`TMP3Encoder.Count1Value` now returns zero for any index past 575, and both the
cost calculation and the emitter go through it, so the two see the same values
by construction. The same file is 48482 bytes after the fix, the emit mismatch
check no longer fires, and the chaos golden encode is untouched (`16717` bytes,
FNV-1a `$0DCCA333`), so no stored golden file has to be retaken for this one.
`mp3_tone_snr_test` now carries a third row that encodes three seconds of white
noise and fails if the file is more than 5 percent off the size the bitrate
asks for, which is what would have caught this in the first place.

The same probe, run over the bitrate range after the fix, shows where the
encoder actually stands on broadband material (white noise at 0.25 peak,
least squares gain at the best lag, 2 s of the 3 s compared):

- **64** — mono: 5.46 dB; stereo: 1.81 dB
- **128** — mono: 12.71 dB; stereo: 5.50 dB
- **192** — mono: 19.62 dB; stereo: 9.22 dB
- **256** — mono: 24.83 dB; stereo: 12.96 dB
- **320** — mono: 28.49 dB; stereo: 16.45 dB

About 3 dB per doubling, still climbing at 320 kbps: noise is limited by the bit
budget, so more rate does help, and the flat curve that tones show does not apply
here. The gap between the two channels is the expected 3 dB from splitting the
same payload.

## Joint stereo in the encoder

Mid/side was implemented, measured, and then withdrawn. It is written up here
because the numbers are the argument, and because the parts that did work are
worth keeping on record for whoever adds scalefactors.

What was built: a per frame decision, the mid and side signals scaled by
1/sqrt(2) before the analysis filterbank, header mode 1 with mode_extension 2
(ms_stereo on, intensity off), and nothing else - the frame layout, side info
size and the decoder's recombine are unchanged. Both halves of the contract were
verified: an identical left and right pair round trips at the right level, which
only happens when the encoder's 1/sqrt(2) and the decoder's `gainExp - 2` cancel
exactly, and the library's own decoder reads the result, so the header bit and
the recombine path are exercised end to end.

What it measured. Same signal, same rate, one build with the decision and one
with it forced off (`mp3_ms_probe`); figures are SNR of the decoded left and
right channels after removing delay and gain:

- **identical channels** — plain L/R: 65.6 dB; with M/S: 67.0 dB; delta: +1.4
- **90% correlated pair, side 18.7 dB down** — plain L/R: 70.0 dB; with M/S: 64.9 dB; delta: -5.1
- **mono + noise 34 dB down** — plain L/R: 40.7 dB; with M/S: 16.4 dB; delta: -24.3
- **independent noise** — plain L/R: 5.6 dB; with M/S: 5.6 dB; delta: 0.0

At 320 kbps the near-mono row reads 58.3 dB without M/S and 28.4 dB with it, so
this is not a precision floor: the side channel is taking the bits.

Why. This encoder has one global gain per granule and flat scalefactors, so the
side channel gets its own gain and therefore its own full codebook range: a side
channel 34 dB below the mid is coded with the same relative precision as the mid
and costs almost as many bits. The rate loop then coarsens every channel to make
the frame fit, and the error lands in both output channels (L = M + S,
R = M - S). That is the mechanism M/S exists to avoid, and it needs per band
gains to work: with scalefactors the allocation would be per band, and the side
channel could be coded coarsely where it is inaudible instead of competing with
the mid for the whole frame.

So the encoder produces true stereo, the header never advertises joint stereo,
and the decision code is gone rather than dormant. If scalefactors arrive, this
is the first thing to re-measure, and the four cases above are the benchmark.
## Variable bitrate

`TMP3EncoderConfig.VbrTargetSnr` turns on per frame bitrate selection. Zero (or
any value the build does not accept) means the constant bitrate path, which is
unchanged - the tone, encode, smoke, stability and chaos logs are identical to
the byte before this was added. A value in 20..80 is the per granule signal to
noise ratio the encoder aims for; `TMP3Encoder.VbrActive` says which way the
configuration went.

The order of decisions is the opposite of the constant path:

1. For each granule, pick the gain that should reach the target. The first
   guess comes from a closed form: error energy is `nz * step^2 / 12` against the
   granule's sum of squares, invert that for the step, and the step gives the
   gain through the same relation the quantiser uses.
2. That model is optimistic by 6 to 10 dB, because a coefficient quantised to
   zero costs its whole value and the companded domain makes the error grow with
   amplitude. So the gain is then checked against the *actual* reconstruction -
   every coefficient pushed through `q^(4/3)*step`, exactly what the decoder
   will do - and corrected. One gain step is about 1.5 dB, so the correction is
   `(target - measured) / 1.5`, at most three passes, done when the measurement
   meets the target.
3. The frame then takes the smallest Layer III bitrate whose payload holds that
   plan. If even 320 kbps cannot hold it, all granules are coarsened together
   until it fits, so a target that is out of reach saturates at the ceiling
   instead of producing a broken frame.

The Xing header is written with the tag `Xing` and the frames field only; a
byte count is impossible because the size is not known until the frames are
coded, and the flags bit for "bytes present" is simply left clear.

Measured with `mp3_vbr_test` (3 s each, 44.1 kHz, FPC x64; dcc32 and dcc64
produce the same log, byte for byte):

- **1 kHz tone, mono** — Setting: CBR 192; Bytes: 72723; kbps: 193.9; Measured SNR: 69.60 dB
- **1 kHz tone, mono** — Setting: VBR 50 dB; Bytes: 12899; kbps: 34.4; Measured SNR: 51.11 dB
- **six partials, stereo** — Setting: CBR 192; Bytes: 72723; kbps: 193.9; Measured SNR: 56.21 dB
- **six partials, stereo** — Setting: VBR 40 dB; Bytes: 27982; kbps: 74.6; Measured SNR: 40.42 dB
- **six partials, stereo** — Setting: VBR 50 dB; Bytes: 37091; kbps: 98.9; Measured SNR: 50.11 dB
- **six partials, stereo** — Setting: VBR 60 dB; Bytes: 47543; kbps: 126.8; Measured SNR: 59.17 dB
- **digital silence, mono** — Setting: VBR 50 dB; Bytes: 12377; kbps: 33.0; Measured SNR: -
- **white noise, stereo** — Setting: VBR 20 and 50 dB; Bytes: 120477; kbps: 321.3; Measured SNR: 16.60 dB

Three things that table says, and one it does not:

- The target is met, not approached: 40.42 for 40, 50.11 for 50, 59.17 for 60.
- On the six partials, VBR 60 dB beats CBR 192 on both axes at once - 59.17
  against 56.21 dB in 47.5 kB instead of 72.7 kB. That is the per frame decision
  finding bits the constant rule cannot: a frame that needs 320 kbps gets it,
  the next one drops to 112.
- Silence collapses to 33 kbps, which is the MPEG-1 Layer III floor: 32 kbps is
  the lowest index the table has, so "nothing" cannot get smaller than that.
- White noise is the case where the target is unreachable at any bitrate this
  format allows. It saturates at 320 kbps and lands at 16.6 dB, and the test
  asserts the saturation rather than pretending the target was met. That number
  is also why item 1 of Known limitations exists: without per band gains, flat
  spectrum material is the worst case, and 3.6 bits per sample of budget cannot
  cover it.
## The bit reservoir: a hard frame borrows from a quiet one

Every Layer III frame ends with a payload that carries that frame's Huffman
data. Until now a frame that needed more room than its payload had exactly one
answer here: raise the quantisation step until it fit. That is the mechanism
behind 51.08 dB at 128 kbps and 61.00 dB at 320 kbps on the same six partials -
at the low rate the budget, not the encoder, was setting the quality.

The format has a second answer and it was unused. `main_data_begin` may point
back into the bytes of the previous frames' payloads, so a hard frame can borrow
the slack a quiet frame left behind. The decoder half was already implemented
(`mp3_l3_save_reservoir` and `mp3_l3_restore_reservoir`, which keep the last 511
unused payload bytes); the encoder was the side that always wrote zero.

What was built:

1. `MeasureFrame` decides a frame's geometry before anything is coded. The
   padding accumulator only depends on how many frames went out, so the payload
   size and its start are known in advance - rate control needs that, and so
   does placement.
2. Placement happens in *payload space*, not in file offsets. The decoder's
   reservoir holds payload bytes only - headers and side info never enter it - so
   `main_data_begin` counts back through the concatenation of the previous
   payloads. A frame's data may therefore begin before its own payload, and the
   bytes it borrows physically live at the tail of earlier frames' payloads.
   Space left in front of a frame is zero filled and never read.
3. `AssembleFrame` takes a budget of `payload + borrowable` bytes instead of the
   payload alone, and codes to that budget. It reports the coded bytes and does
   not touch the output. The reservoir moves bytes, never bits: each frame's side
   info still states its granules' exact `part2_3_length`, so the emitter has to
   agree with the plan to the bit.
4. `EncodeAll` runs three passes: code and place, lay the bytes into one payload
   space, then write headers, side info and each frame's payload slice. A frame's
   `main_data_begin` is what it borrowed, clamped to 511.

The first version of this was wrong and the tests said so at once: the side info
was written in the third pass, where `FPlan` already belonged to the last frame,
so every frame but the last described the wrong granules and decoded to noise
(0 to 3 dB SNR). The side info is now produced in pass one, while that frame's
plan is still current.

Measured with `mp3_sf_test`, 3 s, 44.1 kHz, FPC x64, the same material as the
scalefactor table below:

- **1 kHz tone, mono** — Rate: 128; Without reservoir: 69.60 dB; With reservoir: 69.60 dB
- **1 kHz tone, mono** — Rate: 192; Without reservoir: 69.60 dB; With reservoir: 69.60 dB
- **six partials, stereo** — Rate: 128; Without reservoir: 51.08 dB; With reservoir: **51.20 dB**
- **six partials, stereo** — Rate: 192; Without reservoir: 56.12 dB; With reservoir: 56.13 dB
- **six partials, stereo** — Rate: 320; Without reservoir: 61.00 dB; With reservoir: 61.00 dB
- **white noise, stereo** — Rate: 128; Without reservoir: 5.31 dB; With reservoir: **5.83 dB**
- **white noise, stereo** — Rate: 320; Without reservoir: 16.58 dB; With reservoir: **17.13 dB**
- **loud 110 Hz + partials** — Rate: 128; Without reservoir: 66.37 dB; With reservoir: 66.37 dB
- **same** — Rate: 192; Without reservoir: 66.55 dB; With reservoir: 66.55 dB
- **same** — Rate: 320; Without reservoir: 66.58 dB; With reservoir: 66.58 dB

File sizes are unchanged to the byte (48065, 72097, 120163), frame counts
unchanged, and every row decodes through the public decoder.
`temp\det\resv_probe.dpr` parses `main_data_begin` straight out of a produced
stream, to show the feature is engaged rather than merely wired: on 3 s of stereo
noise the maximum is 50 bytes at 128 kbps and 72 bytes at 320, the mean 20 and
35, and no frame comes near the 511 byte limit.

Where the gain shows is what the mechanism predicts. Noise gains half a dB at
both rates because its frames are uniformly expensive and the slack is always
there to borrow. Tones gain nothing because their frames already fit with room to
spare - there is no budget pressure to relieve. The loud-plus-partials case gains
nothing for the same reason. A codec with a masking model would see much more
from the same machinery, because it would push every frame up against the budget
instead of leaving the headroom this one leaves.
## Bit allocation inside a frame
The rate control bisects one offset from each granule's estimated gain and
applies the *same* offset to every granule of the frame. That is right while the
granules look alike and wrong whenever they do not: in a frame that mixes a
transient with near silence the bisection stops at the offset the loud granule
needs, and the bits the quiet granule did not use are never spent at all.

Measured, spending them is worth about a decibel where the budget is tight:

- **six partials, stereo** — Rate: 32; Equal offset: 19.86 dB; Per granule: 19.83; Delta: -0.03
- **six partials, stereo** — Rate: 48; Equal offset: 29.68 dB; Per granule: 29.64; Delta: -0.04
- **six partials, stereo** — Rate: 64; Equal offset: 37.82 dB; Per granule: 37.98; Delta: +0.16
- **six partials, stereo** — Rate: 96; Equal offset: 47.28 dB; Per granule: 47.36; Delta: +0.08
- **six partials, stereo** — Rate: 128; Equal offset: 51.20 dB; Per granule: 52.38; Delta: +1.18
- **six partials, stereo** — Rate: 160; Equal offset: 54.70 dB; Per granule: 54.71; Delta: +0.01
- **loud 110 Hz + two partials 46 dB down** — Rate: 128; Equal offset: 66.37 dB; Per granule: 66.41; Delta: +0.04

How it works: after the bisection settles, the granule that would gain the most
from one step finer - cheapest first - takes the step, provided its cost fits
the slack that is left. One step, not a search, because each candidate costs a
full `BuildPlan` over 576 coefficients and the second step buys a fraction of
what the first does. Every granule is then rebuilt from its own offset and the
total is checked against the budget before anything is emitted, so a plan that
does not fit is still impossible: the reservoir and the frame geometry have not
changed, only which granule gets the last few hundred bits.

Two things worth knowing. The tone test's golden hash did **not** move
(`CF93BE941639AEDA`): a pure tone leaves less than the 32 bit threshold of slack,
so the allocation never runs, which is exactly the property that makes it safe
to bolt onto a rate loop that was already tuned. And the negative rows at 32 and
48 kbps are not a regression in disguise - the granule that took the step spent
bits that the equal offset had left idle, and the result lands within 0.04 dB
either side, which is the resolution of the quantiser at that rate, not a trend.

Speed did not move: `mp3_platform_test` still reports 13.9x realtime for 60 s of
stereo on FPC x64 (13.3x before, measured on a different run, same machine), and
`-dMP3_NO_PERGRANULE` builds the old behaviour for an A/B.
## Per band scalefactors: built, measured, left off
A Layer III granule has one global gain and up to 21 scalefactors, one per long
band. A scalefactor multiplies that band's reconstruction by 2^(-sf/2), so a
positive scalefactor buys a finer step for one band at the price of 11*slen1 +
10*slen2 bits for the granule. This encoder shipped without them. They were
implemented, measured, and are not enabled: the measurements below are why, and
the code stays behind `-dMP3_SF_PERBAND` so the next person inherits a working
experiment instead of a rediscovery.
What was built:
1. `ComputeScalefactors` looks at each band's peak against the granule peak and
   asks for `round(alpha * 2 * log2(peak / bandPeak))` scalefactor units, clamped
   to 15. Alpha 1.0 aims at equal relative error in every band.
2. The cheapest `scalefac_compress` entry that can carry both halves of the
   pattern is chosen from the sixteen the format has; groups 0 and 1 use slen1,
   groups 2 and 3 slen2, and the values are clamped to the widths it allows.
3. `BuildPlan` divides each coefficient by its band's step instead of the flat
   one, `EmitScalefactors` writes the values in front of the Huffman data, and
   the bit count goes into `part2_3_length`, which is where the decoder expects
   to find them.
4. `MP3_SF_ON` is a compile time constant, so a build without the define emits
   the same bytes it did before the code existed. That is checked: the tone test
   log hashes to the same value with the code present and off.
The sign and the scale were derived from the decoder, not guessed. Its
`mp3_l3_decode_scalefactors` ends in `scf[i] = gain * 2^(-(sf shl (scalefac_scale
+ 1)) / 4)` with `scalefac_scale = 0`, so the exponent is sf/2 and one
scalefactor is 3.01 dB. The first attempt used sf/4 - twice the step it should
have been - and the tone test fell from 69.6 to 17 dB in a way that pointed
straight at the derivation. With sf/2 the same test passes at 67.1 dB worst case
against 65.4 for flat.
Measured with `mp3_sf_test`, 3 s per case, 44.1 kHz, FPC x64. Every row decodes
through the public decoder, in both variants:

- **1 kHz tone, mono** — Rate: 128; Flat (baseline): 69.60 dB; sf, alpha 0.75, max 15: 69.66; sf, alpha 0.75, max 4: 69.67; sf, alpha 0.05: 69.63
- **1 kHz tone, mono** — Rate: 192; Flat (baseline): 69.60 dB; sf, alpha 0.75, max 15: 69.68; sf, alpha 0.75, max 4: 69.67; sf, alpha 0.05: 69.63
- **six partials, stereo** — Rate: 128; Flat (baseline): 51.08 dB; sf, alpha 0.75, max 15: 35.18; sf, alpha 0.75, max 4: 46.61; sf, alpha 0.05: 50.59
- **six partials, stereo** — Rate: 192; Flat (baseline): 56.12 dB; sf, alpha 0.75, max 15: 37.87; sf, alpha 0.75, max 4: 50.65; sf, alpha 0.05: 55.35
- **six partials, stereo** — Rate: 320; Flat (baseline): 61.00 dB; sf, alpha 0.75, max 15: 39.35; sf, alpha 0.75, max 4: 52.31; sf, alpha 0.05: 60.73
- **white noise, stereo** — Rate: 128; Flat (baseline): 5.31 dB; sf, alpha 0.75, max 15: 4.27; sf, alpha 0.75, max 4: 4.27; sf, alpha 0.05: 5.31
- **white noise, stereo** — Rate: 320; Flat (baseline): 16.58 dB; sf, alpha 0.75, max 15: 14.80; sf, alpha 0.75, max 4: 14.80; sf, alpha 0.05: 16.58
- **loud 110 Hz + two partials 46 dB down** — Rate: 128; Flat (baseline): 66.37 dB; sf, alpha 0.75, max 15: 64.20; sf, alpha 0.75, max 4: 66.16; sf, alpha 0.05: 66.21
- **same** — Rate: 192; Flat (baseline): 66.55 dB; sf, alpha 0.75, max 15: 65.29; sf, alpha 0.75, max 4: 66.51; sf, alpha 0.05: 66.56
- **same** — Rate: 320; Flat (baseline): 66.58 dB; sf, alpha 0.75, max 15: 66.62; sf, alpha 0.75, max 4: 66.62; sf, alpha 0.05: 66.59

Four things the table says:
- Alpha 0.05 converges back to the baseline (50.59 against 51.08 on the music
  case), which is what proves the implementation is consistent: as the requested
  refinement goes to zero, so does its effect. The residual half dB is the
  scalefactor bits themselves, paid for nothing.
- Full refinement loses 16 dB on the six partials at 128 kbps. Capping it at
  four units (12 dB) still loses 4.5 dB. There is no alpha in between that wins:
  the loss is monotone in how much is requested.
- The material that was supposed to benefit - a loud low band with two partials
  46 dB down - shows the two quiet partials at 0.0 dB amplitude error under the
  flat encoder already. The DFT bin probe in the test was added to look for the
  case scalefactors were meant to rescue, and it found no case to rescue: the
  -72 dB energy floor already keeps those partials alive.
- Pure tones gain 0.06 dB. That is the whole upside.
Why it loses, stated plainly: with a uniform log-cost bit model, minimising
total squared error over the bands gives a *constant* step in every band, not a
constant relative error. Equal relative error makes the loud bands pay for the
quiet ones, and an energy weighted SNR - which is what the ear's dominant bands
look like - charges that back immediately. Scalefactors pay only when the bits
follow a masking curve, where the allowed noise per band is set by what the ear
cannot hear rather than by the band's own level. This encoder has no
psychoacoustic model, so it has nothing to feed them with.
What it would take to make them pay: a masking model (spreading function plus
absolute threshold), per band allowed noise, and bit allocation against that
instead of against the band peak. That was built next. The section that
follows reports what it measured.
None of this is a licence to hide the code: `mp3_sf_test` is a permanent test,
it passes in the default build, and it prints the same table for both variants
so the next measurement starts from a number rather than from an opinion.
The test also carries two checksums per row, and they are worth more than they
look. `inp` is FNV-1a over the source samples and `fnv` over the encoded bytes.
Run on three toolchains, `inp` is identical everywhere and `fnv` is not: FPC and
dcc64 agree on the 192 kbps music row and disagree on the 128 and 320 ones, and
dcc32 disagrees in more places still. Same size, same frame count, same SNR to
0.01 dB, different bytes. Two compilers do not produce the same file, and
chasing that down was worth a round because the first answer turned out to be
wrong.

The obvious suspect was the startup trigonometry: the filterbank used to build
its analysis matrix, its synthesis matrix and its MDCT window by calling `Cos`
and `Sin`, and two RTLs are not required to agree on the last bit. Measured, they
do not. `temp\det\det_probe.dpr` hashes each block separately: the analysis
matrix over 32x64 came out `BA526A59` on FPC and `B4D8EB85` on dcc64, the
synthesis matrix `D1053123` against `A3585FA5`, and `Log2`, `Ln` and `Power` in
Double disagreed too, while the MDCT cosine, the MDCT window, `Sin` and `Power`
in Single already matched.

So those tables are now frozen: `Z.MP3.Filterbank.Tables.inc` holds all four as
IEEE-754 bit patterns (`$XXXXXXXX` LongWords), generated once by
`temp\det\gen_tables.dpr` from the formulas the unit used to evaluate, and
loaded through `MP3FBBitsToSingle`. `temp\det\table_check.dpr` compares the
frozen values against the runtime values all four blocks used to produce: all
four are bit identical, largest difference 0.00E+000, and the startup code no
longer calls `Cos` or `Sin` at all.

Freezing them changed nothing in the output. Not one byte: at the time, the FPC
golden log still hashed to `400E9A122480B0FC` and the three toolchains still
produced the same three streams, with the same disagreements, as before the
tables were frozen. (That hash is history now. The bit reservoir changed every
frame's side info afterwards and the golden log moved to `CF93BE941639AEDA`; the
freeze was measured before that landed, and it was byte neutral then.) That is a result, not a failure to notice one - it says the nondeterminism
in the tables is real but too small to move a quantiser decision on this
material, so the byte difference has a different cause.

The different cause is the analysis filterbank's arithmetic, and it is small.
`temp\det\fb_check.dpr` feeds 4134 blocks of LCG noise (no trigonometry in the
input at all, so both builds provably consume the same samples: `pcm_hash`
`3FAD55EF` on both) and hashes the 32 subband samples per block: `1C338EE7` on
FPC against `75A443B8` on dcc64 and dcc32. The window taps hash `24116AC5`
everywhere. `temp\det\fb_val.dpr` prints raw IEEE bits and shows the size of the
disagreement: 1 to 4 ULP per subband sample, the last bit or two of a Single.
That is enough, occasionally, to put a coefficient on the other side of a
rounding boundary in the quantiser, and then the Huffman data differs.

Three things were ruled out before accepting that:

- The SIMD kernels. `MP3SIMD_SetEnabled(False)` does not move either hash, so
  the analysis path never entered an assembly kernel; the kernels serve
  synthesis.
- Single expression semantics. `temp\det\fp_probe.dpr` runs the same 64 term dot
  product with a Single accumulator, a Double one, and with each product forced
  through a variable, and FPC and dcc64 agree bit for bit on every variant. So
  neither compiler is simply "more precise" than the other in general.
- The accumulator. Rewriting both dot products in `MP3AnalysisBlock` to sum in
  Double was tried and reverted: the hashes still differed, so the freedom is in
  the rounding of the individual products, not in the reduction order.

What is left is compiler freedom in lowering a multiply and an add inside this
unit, and there is no source level spelling of a Single dot product that removes
it on both toolchains. Bit exact streams across compilers would therefore need a
fixed point filterbank - the usual way codecs get there, and a genuine change of
kernel rather than a table freeze. It buys conformance to nothing: ISO/IEC
11172-3 measures decoder conformance by RMS error against reference output, not
by stream identity, and these streams decode to the same samples to within the
same tolerance on all three toolchains.

So the property this library claims is the one it has: same source, same
behaviour, SNR agreeing to 0.01 dB across FPC, dcc32 and dcc64, with the frozen
tables removing the RTL from the picture at startup. Byte identity across
compilers is explicitly not claimed, and `mp3_sf_test` prints the checksums that
say so rather than hiding them.
## The masking model: built, measured, also left off
The section above ended by naming the missing piece: a masking model. It was
built, driven from the same 21 long bands, measured on the same harness, and it
did not pay either. It ships disabled, behind the same `-dMP3_SF_PERBAND`.

What was built:

1. `ComputeMasking` sums each band's energy, spreads it across the neighbouring
   bands at 25 dB per band going up in frequency and 10 dB per band going down,
   and divides by the sum of those weights. That division is the whole difference
   between a model and a toy: without it a flat spectrum comes back some 20 dB
   louder than it went in, every threshold is inflated, and the encoder throws
   away detail the ear can hear.
2. `ComputeScalefactors` converts the allowance into a target step per band. A
   uniform quantiser over `width` coefficients at step q puts `width*q^2/12` of
   noise into the band, so the step that spends exactly the allowance is
   `sqrt(12*allowance/width)`; the scalefactor is how far that lies below the
   global step, in units of 3.01 dB.
3. `BuildPlan` uses the same allowance to decide what to zero: a coefficient
   whose own energy is below its share of the allowance cannot be heard. The
   larger of that and the old peak relative floor wins, so the model can only
   ever remove what it has a reason to remove.
4. Both halves hang off one compile time constant. With the define absent the
   compiler folds the model away and the bytes are the 1.2 stream: the tone test
   log hashes to `CF93BE941639AEDA` either way, which is the check that this is
   really off and not merely quiet.

Two mistakes of mine, both found by measuring rather than by reading:

- The first zeroing compared each coefficient against the band's *whole*
  allowance instead of that coefficient's share of it. A band of twenty
  coefficients then zeroed everything quieter than a fifth of its total energy,
  and the quiet case fell from 66.6 dB to 24.0 dB at every bitrate. Dividing by
  the bandwidth fixed it.
- The first noise target was 18 dB below the threshold, which sounds strict and
  is not: the threshold normalises to the band's own energy, so "18 dB below the
  mask" is an 18 dB band SNR. 45 dB is the value that behaves.

Measured, stereo, 3 s, 44.1 kHz, FPC x64, flat scaling against the model in both
of its forms:

- **six partials** — Rate: 32; Flat (baseline): 19.86 dB; Model + scalefactors: 12.23; Model, zeroing only: 19.86
- **six partials** — Rate: 64; Flat (baseline): 37.82 dB; Model + scalefactors: 32.13; Model, zeroing only: 37.82
- **six partials** — Rate: 128; Flat (baseline): 51.20 dB; Model + scalefactors: 50.21; Model, zeroing only: 51.03
- **six partials** — Rate: 160; Flat (baseline): 54.70 dB; Model + scalefactors: 54.09; Model, zeroing only: 54.31
- **loud 110 Hz + two partials 46 dB down** — Rate: 32; Flat (baseline): 41.07 dB; Model + scalefactors: 32.65; Model, zeroing only: 41.07
- **same** — Rate: 64; Flat (baseline): 60.36 dB; Model + scalefactors: 53.87; Model, zeroing only: 59.66
- **same** — Rate: 128; Flat (baseline): 66.37 dB; Model + scalefactors: 63.81; Model, zeroing only: 63.94

Three reasons it loses, in order of how much they cost:

- A scalefactor can only refine a band; there is no way to ask for a *coarser*
  step on a band that does not need one. The format's global gain plus a non
  negative per band multiplier therefore cannot express the allocation a model
  wants: buying precision for one band means coarsening every band through the
  global gain.
- With the spreading normalised, a band's threshold is proportional to that
  band's own energy, so the target step is close to what a single global gain
  already does. The model then asks for near uniform refinement, clamps at
  fifteen units, and the rate loop raises the gain until quantised magnitudes
  start hitting the 8206 ceiling - which is what the 32 kbps rows show.
- The zeroing half is perceptually right and metrically wrong. It removes the
  -60 dB MDCT leakage skirt around a partial, which an energy weighted SNR
  counts in full: the 1 kHz tone case drops from 69.60 to 63.16 dB while nothing
  audible changed. A suite that judges by SNR will always call that a loss.

What would make it pay is the structure real encoders use and this one does not
have: an outer loop that measures the error left in each band after quantisation
and raises that band's scalefactor until the error is under its threshold, with
the inner loop re-fitting the global gain afterwards. That is a different
encoder, not a flag, and this section exists so the next attempt starts from
these numbers instead of from an opinion.

## Short blocks: built, measured, switched off
The masking section was written and left off because it lost on the numbers.
This one ends differently: the transform, the placement, the transition windows
and the allocation all measure transparent on the test material now, and the
mode is still off, because a mode that is only *neutral* has to earn a default
change rather than assume one. `MP3EncoderShortThreshold` is the switch; it is
`0.0`, and at zero `DecideBlockType` sets every granule to long and the rest of
the short path is dead code. The check that this is truly off rather than merely
quiet is that `mp3_emit gen` produces byte identical files whether the threshold
is left alone or passed as `0`.

What was built:

1. `MP3MdctShort` in `Z.MP3.Filterbank.pas`: the 3x6 forward transform, with
   the `sin(pi/12*(n+0.5))` window and the cosine table built at init rather
   than typed in.
2. `DecideBlockType`: energy of the 18 samples in each of the three six sample
   windows, and the granule goes short when the loudest window beats the
   quietest by the threshold ratio. 4.0 is 6 dB.
3. The short side information: `window_switching` 1, `block_type` 2 - or 1 and 3
   for the transition granules - two five bit table selects, three
   `subblock_gain`, no region counts, which is what the decoder's switching
   branch reads, so the granule stays 59 bits whatever its type.
4. The short scalefactor grid, read from `mp3_scf_short` row by row at create
   time: thirteen bands of three windows, 576 coefficients, and region 0
   covering the 32 coefficients of the first eight entries.

Measuring found one defect that explained the rest at once: the short transform
wrote its coefficients onto the scale factor band grid using subband indices. A
subband produces six coefficients per window and a scale factor band is four to
forty lines wide, and `FShortOffset` has fourteen entries while the loop runs
thirty two subbands. Writing subband b's output at the scale factor band offset
therefore both misplaced it and wrote past the offset table, over the
coefficients of the granule's other two windows. The signature was a coefficient
energy of 1.4e-6 against a long granule's 300 for the same signal. The earlier
"9.4x low" reading was the same defect seen through a peak, which is a poor
statistic here: a twelve sample window does not resolve a 1 kHz tone and
legitimately splits it across windows.

The fix is two steps. Transform all thirty two subbands into a window major
scratch array, `tmp[w * 192 + band * 6 + k]`, then permute into the bitstream's
scale factor band order, band `s` taking the lines from `FShortOffset[s] div 3`
onward in each of its three windows. Both grids are respected and the level
matches: a 1 kHz tone coded entirely as short blocks decodes to the source RMS,
and dense music at 320 kbps to correlation 1.000000 against 1.000000 for long.
Two defects used to sit on top of this, both on material whose energy is
concentrated - a steady tone overshooting its peak to full scale at 320 kbps and a
lone impulse smearing to 0.05 correlation - and both are gone; the paragraphs on
the per window gain and on the transition windows record what they were.

The window view is a separate question, and timing rather than amplitude decides
it. The view holds the tail of the granule before last, the previous granule and
the current one, forty two samples; window `w` reads `ext[6w+12 .. 6w+23]`, which
starts at the previous granule's sample 6. The three candidate offsets were built
and the decoded impulse located against the same impulse coded as long blocks:

- **long block reference** — Best lag: 254; Correlation: 0.9968; Impulse peak: 0.6075
- **0, six samples early** — Best lag: 237; Correlation: 0.9950; Impulse peak: 0.6087
- **6** — Best lag: 246; Correlation: 0.9941; Impulse peak: 0.3773
- **12** — Best lag: 254; Correlation: 0.9922; Impulse peak: 0.6009

Anchor 12 is the one whose lag equals the long block reference to the sample, and
that is the property that matters: a stream that switches block types must not put
the two types on different timelines. Burst material at 128 kbps with the
threshold at 3.0, so only the attacks go short, measures lag 0 against the all
long encode of the same material. Anchors 0 and 6 also survive an all short round
trip but land 17 and 8 samples early, and anchor 6 halves the impulse amplitude -
each of those is a click at every switch.

Two smaller defects came out of the same session. The overlap history needs one
granule more than `FPrevSub` held, so `FPrevTail` keeps the previous granule's
last six subband samples. And `PrepareFrame` snapshots and restores it along with
`FPrevSub`; without the restore a repeat prepare - and the rate loop prepares a
frame several times - fed the transform a tail left by the attempt before it. That restore was still
incomplete: the polyphase filter keeps a 512 sample history of its own, and it
advances on every prepare, so a second prepare filtered the same PCM through a
window that already held it. The snapshot now covers `FAnalysis` too; measured,
the coefficient sum of a 320 kbps frame moved from 513 to 736 when the frame was
prepared a second time, and now does not move at all.

What kept this switched off was the bit allocation, and that is now built. A
short granule is thirty nine `(band, window)` entries, and the format spends
three bits per window on `subblock_gain` for exactly this: the decoder folds the
gain into the scalefactor exponent, so the encoder may quantise that window with
a coarser step that the gain cancels on decode. `BuildPlan` now takes each
window's peak, sets the gain from its ratio to the granule peak, and multiplies
the coefficients it quantises by the same factor.

The per window gain was the last piece to fall, and it fell by being switched
off. `subblock_gain[w]` lets a quiet window be quantised at a step finer by that
gain while the decoder scales it back, which is what keeps one loud window from
setting the step for all three. The encoder forms it - the rounded base two
logarithm of the window's peak ratio - and asks for none of it
(`MP3_ENC_SHORT_GAIN_MAX = 0`), because every non-zero request measured worse on
the one signal that needs it. A 200 sample 3 kHz burst, coded entirely as short
blocks at 320 kbps:

- **none** — Correlation: 0.998554; Peak: 0.6074; RMS ratio: 0.9922
- **one step** — Correlation: 0.266099; Peak: 0.9441; RMS ratio: 2.3611
- **three steps** — Correlation: 0.684973; Peak: 0.5519; RMS ratio: 0.9461
- **unclamped** — Correlation: 0.690319; Peak: 0.5519; RMS ratio: 0.9461

Dense music and a steady tone measure 1.000000 whether the gain is asked for or
not, so they cannot vouch for it either way. The level moving by roughly 1.5
times at a cap of one, in both the six decibel and twelve decibel readings of the
decoder's exponent, is the part that is not explained yet: no single convention
accounts for it. The encoder therefore spends the three bits on zeros and the
constant carries the numbers, so the next attempt starts from measurement.

Allocation alone does not make the mode usable at every bitrate, so the encoder
now refuses it where it is not. `MP3EncoderShortMinKbps` is 160 per channel, and
`DecideBlockType` returns long before it measures anything below that, which is
what closes the 128 kbps collapse rather than describes it: the output there is
byte identical to an all long encode. Dense mono music, three seconds, one run,
all short against all long:

- **320 kbps** — Short: 1.000000; Long: 1.000000
- **192 kbps** — Short: 1.000000; Long: 1.000000
- **160 kbps** — Short: 1.000000; Long: 1.000000
- **128 kbps and below** — Short: refused, same bytes as long; Long: 1.000000

A run of short granules is bracketed by the transition windows. The format has
four block types and the two the mode needs are the ones that enter and leave it:
block type 1 starts an eighteen sample half with the long window and ends it with
six samples at full weight, then a six step fall and six zeros, and block type 3
is the same shape reversed. Their first eighteen samples are exactly
`mp3_g_mdct_window[18..35]` in Z.MP3.Tables.inc - the table the decoder already
read them from - so the encoder builds the two windows from that shape rather
than from a second opinion about the standard.

The type is assigned causally, from the previous granule alone: a short granule
after a long one is type 1, a short granule after a short one is type 2, and the
first long granule after a run is type 3. No look ahead is needed for a legal
sequence, and the sequence is legal by construction.

What that stops costing is measurable on the material that showed the damage
before. Three seconds of dense mono music, one run, both block types from the
same source:

- **160 kbps** — Switching (threshold 3): corr 0.999996, lag 1056; All long: corr 1.000000, lag 1056
- **192 kbps** — Switching (threshold 3): corr 1.000000, lag 1056; All long: corr 1.000000, lag 1056
- **320 kbps** — Switching (threshold 3): corr 0.999994, lag 1056; All long: corr 1.000000, lag 1056

The lag is the long block's to the sample, which is the property that matters:
before the transition windows existed the same switch moved the timeline and took
0.4475 at 320 kbps. The byte count is identical to all long at every rate,
because the frames are constant bitrate and a plan that fits is a plan that fits.
The same burst that used to smear now decodes at 0.998554 with its peak within
0.02 percent of the source, at 160, 192 and 320 kbps, and at the long block's own
lag. `Z.MP3` and ffmpeg decode the transition streams above to the same samples,
and `ffmpeg -v verbose` reports no overread on them.

Why a stream that is only neutral stays switched off: short blocks exist to stop
the quantisation noise of an attack from spreading over twenty six milliseconds,
and this library's long block already measures 1.000000 correlation on every
piece of test material at these rates. A mode that cannot be shown to beat the
default has to be opt in; the numbers above say it no longer loses, not that it
now wins.

Every test above compares the encoder against this library's decoder. Both halves
could agree on a wrong reading of the standard and all of them would still pass,
which is exactly the risk a change like short blocks or joint stereo carries.

`test\codec\conformance.ps1` closes that hole. It encodes five kinds of material,
mono and stereo, at 128, 192 and 320 kbps, decodes every stream twice - once
through Z.MP3 and once through ffmpeg - and compares the two decodes.
`test\codec\mp3_emit.dpr` is the tool underneath: `gen` writes the source WAV,
the MP3 and this library's decode, `cmp` reports how far two WAVs differ, and
`diff` locates where they part company, which is what decides whether the stream
or the decoder is at fault.

Current result: 30 cases, 30 pass, every one of them to 1 LSB; the widest RMS is
-95.2 dBFS. One row used to sit exactly on the criterion with nothing to spare:
white noise, stereo, 192 kbps - 96 kbps per channel - at -46.0 dBFS with errors of
677 LSB against a limit of 2000. The error was not spread over the spectrum: a 576
point comparison of one granule put 11 percent of the 22.05 kHz component between
the two decoders and under 0.3 percent at every bin below 17 kHz. How many trailing
MDCT lines the encoder sends turned out to be all of it - one line dropped, 418
LSB; two dropped, 1 LSB; every count tried from two to eighteen identical. The
encoder now leaves the last two lines, 21.97 and 22.05 kHz, unsent
(`MP3_ENC_TOP_LINES_ZERO`). Why those two coefficients read differently inside
another decoder is still unidentified, and the comment on that constant says
exactly that. What it is not: the decoder (a LAME 96 kbps stream of the same
material decodes 1 LSB in both, -101 dBFS), the band tables (a 21.8 kHz tone
decodes 1 LSB both ways), the requantiser table (worst relative error 0.0001
percent across its whole range) or joint stereo (L=R and L=-R streams measured
identically).

The click row is also why the criterion is dBFS and not correlation. The first
version of the script asked for correlation 0.9995 and failed that case at
0.9983. The samples then said the two decodes differ by at most 375 LSB with an
RMS of 13 LSB - the file is three seconds of near silence with twelve clicks, so
the correlation was measuring the silence, where all that is left is the 16 bit
rounding of two different float pipelines. Correlation on sparse material does
not measure anything; the script now judges on the audible error and prints both
numbers so nobody has to take that on trust.

## Tests

- **`test\platform\mp3_platform_test.dpr`** — the acceptance test: three sample rates, mono and stereo, multi tone, determinism, 60 s stress
- **`test\smoke\mp3_api_smoke.dpr`** — every public symbol of every unit, normal path, boundary case and illegal input; 138 checks
- **`test\stability\mp3_stability_test.dpr`** — long run, 500 open/close cycles, random parameters, random and corrupted byte streams, truncation, seeks, four concurrent decoders
- **`test\chaos\mp3_api_chaos.dpr`** — a hostile caller: nil pointers, nonsense parameters, calls in the wrong order, files that are not what they claim, 4000 random API calls, heap balance; 245 checks
- **`test\codec\mp3_encode_test.dpr`** — per case encode quality table (tones, silence, impulse, noise)
- **`test\codec\mp3_tone_snr_test.dpr`** — one tone per frequency, seven points including both band edges, 60 dB floor; left tone against right digital silence, which must decode to zero; and white noise whose file size must match the bitrate, which is how a dropped frame shows up
- **`test\codec\mp3_vbr_test.dpr`** — per frame bitrate selection: the requested SNR is checked against the measured one on a tone, a six partial stereo signal and white noise, silence must collapse to the 32 kbps floor, the frame headers are rescanned to prove every one parses, and an unreachable target must saturate at 320 kbps
- **`test\codec\mp3_sf_test.dpr`** — per band scalefactor A/B: ten material and bitrate rows, each encoded, parsed frame by frame, decoded and measured; prints per partial amplitude error through a DFT bin probe, which is the view the energy weighted SNR hides. Passes with the feature on and off, and the delta between the two logs is the measurement
- **`test\codec\conformance.ps1`** — the same streams decoded by an outside decoder: 30 cases through ffmpeg, agreement required in dBFS, not in correlation
- **`test\codec\mp3_emit.dpr`** — the tool behind it: generate, encode, decode, compare two WAVs, locate where two decodes differ; `gen` takes an optional sixth argument, the short block threshold, so a long and a short encode of the same material can be diffed
- **`test\codec\mp3_decode_test.dpr`** — decoder against reference bit streams
- **`test\codec\mp3_facade_test.dpr`** — the facade round trip
- **`test\simd\mp3_simd_test.dpr`** — the optional kernels: build identity, switch behaviour, 2000 block parity, 20 s decode parity and speed, bad input; 17 checks

`mp3_platform_test` is the one that must pass everywhere. The others answer the
questions a library has to survive before it ships: does every entry point keep
its contract on garbage, does it still work after hours of use, and does it
survive a user who calls the API in every order except the documented one. All
of them write only temp files, print one line per check and exit non zero on
failure:

```
RESULT: PASS
```

`mp3_api_chaos` takes an optional first argument that selects sections, for
example `mp3_api_chaos 5` runs only section 5. The nine sections are:

1. nil and empty contracts: every pointer taking entry point must return an
   error code, never crash.
2. boundary and nonsense parameters: sample rate and bitrate indices at 0,
   negative and 44101, bit writer with a negative capacity, Huffman table numbers
   from -2 to 40, window taps outside 0..511.
3. lifecycle in the wrong order: read before init, seek past the end, read at
   `High(UInt64)`, an encoder built from an invalid config, encode calls with a
   negative count that must leave the instance usable.
4. random and hostile byte streams: 20000 header parses and 500 decodes over
   random bytes, an ID3v2 size field of `0x7F7F7F7F` that must be clamped.
5. files that are not what they claim: empty file, text file, MP3 fed to the WAV
   reader, directory as a file, WAV truncated inside the `fmt` chunk, 4 bit PCM
   WAV, zero channels, zero rate.
6. one format fed to the other reader, then decode, re-encode, decode with
   correlation above 0.85.
7. monkey: 4000 random calls over 16 entry points with parameters drawn from
   the whole 32 bit range, zero exceptions allowed, and the golden encode must
   still match byte for byte afterwards, which proves the heap was not damaged.
8. heap balance: 400 encoder create/encode/free cycles, 300 decoder cycles, 500
   facade write/read cycles, heap growth under 200 KB each.
9. the deep smoke cases: leading ID3v2, trailing ID3v1, 600 bytes of leading
   garbage, a 300 byte truncation, a single flipped bit in the middle, 24 bit
   with an odd frame count, 8 and 32 bit, single frame sources, 320 kbps at
   48 kHz and 32 kbps at 32 kHz.

The stability run is seeded (`SEED_START = 20261203`), so every platform
executes the same 500 fuzz cases, the same truncations and the same seeks. The
chaos run is seeded the same way. The accept/reject counts printed are therefore
directly comparable across hosts, and they match everywhere.

Current results, same sources:

- **Windows 11 x64** — Compiler: fpc 3.2.2; platform: PASS; smoke: 138/138; stability: 25/25; chaos: 245/245; 60 s stereo encode: 13.3x realtime
- **Windows 11 x64** — Compiler: Delphi 37 dcc64; platform: PASS; smoke: 138/138; stability: 25/25; chaos: 245/245; 60 s stereo encode: 12.0x realtime
- **Windows 11 x86** — Compiler: Delphi 37 dcc32; platform: PASS; smoke: 138/138; stability: 25/25; chaos: 245/245; 60 s stereo encode: 17.5x realtime
- **macOS 10.13.6 x64** — Compiler: fpc 3.2.0; platform: PASS; smoke: 138/138; stability: 25/25; chaos: 245/245; 60 s stereo encode: 17.0x realtime
- **Ubuntu 22.04 x64** — Compiler: fpc 3.2.2; platform: PASS; smoke: 138/138; stability: 25/25; chaos: 245/245; 60 s stereo encode: 22.3x realtime
- **Debian 13 aarch64 (QEMU TCG)** — Compiler: fpc 3.2.2; platform: PASS; smoke: 138/138; stability: 25/25; chaos: 245/245; 60 s stereo encode: 1.4x realtime
- **Debian 13 aarch64 (qemu-user)** — Compiler: fpc 3.2.2 aarch64; platform: PASS; smoke: 138/138; stability: 25/25; chaos: 245/245; 60 s stereo encode: -
- **FreeBSD 15.1 x64** — Compiler: fpc 3.2.3; platform: PASS; smoke: 138/138; stability: 25/25; chaos: 245/245; 60 s stereo encode: 22.9x realtime
- **Debian 13 i386 (qemu-user)** — Compiler: fpc 3.2.2 i386; platform: PASS; smoke: 138/138; stability: 25/25; chaos: 245/245; 60 s stereo encode: -

Which rows belong to which revision matters here. The alias reduction inverse
was re-run on Windows x64 under fpc, dcc64 and dcc32, on macOS x64 and on Ubuntu
x64, and `mp3_encode_test` produced the same ten SNR figures to the printed
digit on all four x64 targets (`sine2k_44k` at 66.92 dB, `sine440_48k` at 72.32,
`sine1k_48k` at 81.74, and the 32 bit dcc32 build differing by 0.01 dB on one
case). The aarch64, FreeBSD and i386 rows were produced by the previous
revision and were **not** re-run after it: the change is plain scalar Pascal
with no target gates, which is an argument, not a measurement, and should be
recorded as a gap until those hosts are run again.

The aarch64 numbers are emulated, not native, so the 1.4x says nothing bad about
the codec: every quality figure and every check count is identical to the native
runs. aarch64 was covered twice, on purpose: once inside a full Debian 13
aarch64 virtual machine (QEMU TCG) and once as a cross built binary executed
under `qemu-aarch64 -L <sysroot>`. Both agree with each other and with x64.
Every row above was produced from the CRLF sources in this tree.
Every row also builds and passes `test\simd\mp3_simd_test.dpr` (17/17), which starts by checking that the compile time identity of the build matches the runtime record. The x86 and x86-64 rows take the "Assembler acceleration" path with a real kernel; the aarch64 row reports `compiler=fpc cpu=arm64 target=pascal` and runs the Pascal loops, which is the whole point of running it.

`test\codec\mp3_tone_snr_test.dpr` was run on the five x64 configurations that
were re-tested for the alias fix -- fpc and both Delphi compilers on Windows,
macOS and Ubuntu -- and printed the same table to the hundredth of a dB on all
of them: 72.52 / 71.79 / 69.20 / 69.69 / 67.04 / 70.39 / 68.88 dB for 300, 440,
600, 1000, 2000, 2500 and 5000 Hz, left channel 69.69 dB and right channel
-240.0 dBFS in the isolation row, and 48482 bytes / SNR 5.27 dB in the noise
row. The aarch64, FreeBSD and i386 rows share the gap noted above.

The encoded sizes are byte identical on every platform (32599 bytes for the
2 s 44.1 kHz mono 128 kbps case), so the bit stream is deterministic and not
dependent on floating point differences between targets. The same holds for the
120 s stability case (1920521 bytes) and for the chaos golden encode, which is
16717 bytes and FNV-1a `$0DCCA333` on FPC, Delphi, x64 and aarch64 alike. That
hash moved from `$4FE469C3` when the alias reduction inverse landed: the same
number of bytes, different coefficients inside them, which is exactly what the
chaos section is there to notice. Anyone holding a golden file from an older
build should re-take it once, not treat the mismatch as damage.

`mp3_stability_test` needs a thread driver on Unix; it pulls in `cthreads` in
its `uses` clause, which is why it builds and runs unchanged on FreeBSD and
Linux. On Windows the unit is not referenced.

## Behaviour on bad input

The chaos suite forced a number of explicit decisions, all of them tested:

- `MP3WindowTap` with an index outside 0..511 returns 0; the long block analysis,
  MDCT, IMDCT and synthesis entry points accept nil and return without touching
  memory.
- `MP3HuffTableMaxValue` with a table number outside 0..31, and
  `MP3HuffCount1Cost` / `MP3HuffPutCount1` with a table number other than 0 or 1,
  return 0 instead of reading past the tables.
- `MP3ReadWavFile` and `MP3ProbeWavSizeFile` never let a parse exception escape: a WAV
  truncated inside the `fmt` chunk, a 4 bit PCM file, zero channels or a zero
  sample rate all return `False` with an error message, where they used to raise
  `EReadError` and `EDivByZero`.
- A NaN or infinite sample handed to the encoder is stored as zero, and
  `MP3WriteWavFile` clamps to -32768..32767 instead of raising `EInvalidOp`; a host
  that computes its samples badly cannot take the codec down.
- A trailing ID3v1 block (128 bytes starting with `TAG`) is stripped before
  decoding, so the last audio frame is no longer lost when a tagger appended a
  tag after the audio.

## Demos

The sibling projects on `<demos>` are the working examples, one idea each:

- `_990_MP3_HelloWorld` - encode and decode a tone, report the build identity.
- `_991_MP3_Encode` - WAV to MP3 with a bitrate selector.
- `_992_MP3_Decode` - MP3 to WAV, shows the decode speed.
- `_993_MP3_Batch` - a folder of WAV files, one click.
- `_994_MP3_SimdLab` - A/B the kernels against the Pascal loops on the same PCM:
  timings for each path, and a per sample table of how far the two differ, so
  "the kernel is fast" and "the kernel agrees" are shown, not claimed.
- `_995_MP3_BitrateCurve` - the same signal at every CBR step: bytes against the
  bitrate's own arithmetic, encode time, and the SNR of the decode after a least
  squares fit removes the test partials (so delay, polarity and level do not
  count as distortion).

Every demo answers `--selftest` without the mouse and writes
`<exe>.selftest.log` next to the binary; that is what the regression runs. All
ten - the six Lazarus projects and the four `dcc64` twins - were rebuilt from
this source tree and passed again at 1.5, which is also the check that the
library still links into a GUI project rather than only into the console tests.

A first human launch found a defect `--selftest` could not see. `_994` and `_995`
build their form with `CreateNew` and never called `Show`, while `Application.Run`
only shows a registered main form - so the process sat in an idle message loop
behind a window nobody could see, and the exe looked hung. Both now call `Show`
explicitly and install an `OnClose` handler that terminates the application,
because without a main form LCL keeps the loop alive after the last window is
gone. Verified without a human: the window is visible to `EnumWindows` with the
expected caption, and a `WM_CLOSE` ends the process instead of leaving it
running. `_990` to `_993` use `Application.CreateForm` and were never affected.

Body text is 12 pt, not the 9 pt both the resources and the code built forms were
written at. Ten forms, two construction styles, one rule: `DemoScaleUi` in
`Mp3DemoCommon` multiplies every child's bounds and the form's client area by the
same ratio the font grows by, so the wrap points, the gaps and the anchors of the
9 pt layout survive intact instead of being re-derived by hand in twenty places.
Labels and the memo - the two controls that carry their own face - are set
explicitly and everything else follows the form. A form built with `CreateNew`
carries no font at all (`Font.Size` reads 0), so the helper seeds the LCL default
9 before it divides; the first version divided by that zero and the process hung
before writing a single log line, which is what the ten `--selftest` runs caught.
The visual pass was finally done on a real desktop. A window started from an
automation shell never reaches the interactive desktop - it lands in another
window station, so it is invisible and never paints - but the same exe started
through a scheduled task created with `/it` (run only when the user is logged on)
comes up on the desktop with the user's own window station, and the accessibility
layer can then bind it by pid. That is how all six forms below were opened,
clicked, resized and closed without asking anyone to double-click anything.
What this still does not answer is how a form looks. `--selftest` creates the
window and calls the same routines the buttons call, so layout, font size,
anchoring, tab order and hit areas stay outside its reach. That pass belongs to
human eyes, against the checklist the forms were written to: body text at 12 pt
or more, every control still inside its anchor at any window size, the click path
written into the label, no clipped glyphs on CJK strings.

## Known limitations

These are real and measured, listed so nobody has to rediscover them:

1. One global gain per granule, and no working psychoacoustic model: one was
   built and measured - see "The masking model" above - and is off because it
   lost at every rate tried. The bit budget is filled by bisecting that gain and
   then handing the leftover to one granule - see "Bit allocation inside a
   frame" - not by shaping noise per band. Music is
   acceptable at 128 kbps and up; noisy stereo material at 128 kbps loses
   detail: the noise case in `mp3_encode_test` comes back at 2.2 dB with a
   correlation of 0.85 and a 3x peak error, because 576 coefficients per
   granule with no scalefactors have to be coded with about 400 bits. A wider
   sweep of the same signal says this is the rate, not a defect: white noise
   gains about 3 dB per doubling of the bitrate and keeps gaining, unlike tones,
   which flatten out once the quantiser grid is the limit. Item 10 gives the
   tone side of that picture.
2. Per band scalefactors are off, so the quantisation step is one number for
   the whole granule. Tones are now clean everywhere including band edges (67 to
   82 dB, see "Alias reduction in the encoder" - that edge damage was a real
   bug and is fixed), but a granule whose energy spans many bands still cannot
   spend its bits where they matter.
3. No joint stereo. Mid/side was implemented, measured and withheld: without per
   band gains it loses up to 24 dB on near-mono material and gains 1.4 dB only
   on identical channels, so every frame is coded as true stereo. Numbers and
   mechanism in "Joint stereo in the encoder" above.
4. The bit reservoir is used by the constant bitrate path only. The variable
   path picks a bitrate per frame from the plan instead, so every one of its
   frames carries its own data and sets `main_data_begin` to zero. That is a
   deliberate split, not an oversight, and the cost is small because VBR already
   answers a hard frame by giving it a higher bitrate.
5. The encoder is not reentrant: one instance per thread, the decoder is.
   `mp3_stability_test` runs four decoders in parallel and they agree sample for
   sample with the single threaded decode.
6. The WAV reader accepts mono and stereo only. A three channel file is
   rejected with `unsupported channel count 3`, which is correct for a codec
   that can only store two channels, but it is a limit of the facade, not of
   the WAV format.
7. `MP3WriteWavStream` / `MP3WriteWavFile` always write 16 bit PCM. They reject a zero or negative
   rate/channel count; it does not silently produce a header no reader can
   parse.
8. `MP3HuffPairCost` takes magnitudes, not signed values. The sign of a value
   is a property of the value, not of the pair, and costs one bit per nonzero
   value on the wire. `MP3HuffPairCode` returns the bare code word without
   those sign bits, so `cost >= codeBits` always, with equality only for (0,0).
9. `MP3SynthesisBlock` returns the ISO scale divided by 32, matching the
   decoder's own synthesis matrixing. `MP3AnalysisBlock` and
   `MP3SynthesisBlock` are a perfect reconstruction pair (correlation 1.00000,
   gain 1.0000, lag 921 samples); the phase of the MDCT overlap is not
   something a caller has to compensate.

10. Delphi for Win64 cannot compile inline assembler at all, so a dcc64 build
   always runs the Pascal loops and decodes 1.5x to 2.2x slower than the same
   sources under FPC. That is a limitation of that compiler, not of the switch:
   the same `Z.MP3.Simd.pas` gives a dcc32 build its x86 kernel and an FPC x64
   build its x64 kernel, and every other target builds unchanged.
11. Above 160 kbps the extra bits are still mostly not spent, and the level at
   which it stops has moved up by 41 dB. `_995_MP3_BitrateCurve` measures the
   three partial signal at 56.24 dB (64 kbps) and 67.35 dB at 160 and 320 kbps;
   before the alias reduction inverse it sat at 26.2 dB at every rate from 64
   kbps up. The trace shows the same cause as before: one global gain is
   bisected until the frame fits, and for this signal the finest plan that fits
   at 160 kbps is already the plan used at 320 kbps, so the rest of the payload
   is zero filled. What is left is quantiser precision, not spendable headroom:
   more gain levels per band (scalefactors) is what would use it.
12. Short blocks are implemented, allocated per window, bracketed by the
   transition windows, and switched off by default. A granule is allocated over
   its thirty nine `(band, window)` entries, a run of them opens with
   `block_type` 1 and closes with 3, and the per window `subblock_gain` is formed
   but asked for as zero because every non-zero value measured worse. All short
   against all long, three seconds of dense mono music: 1.000000 at 160, 192 and
   320 kbps, at the long block's own lag; the 200 sample burst that used to smear
   now measures 0.998554 at all three rates. Below 160 kbps per channel the
   encoder refuses short blocks outright (`MP3EncoderShortMinKbps`) and emits the
   long block bitstream byte for byte. The mode stays off because it is only
   neutral, not better: `MP3EncoderShortThreshold = 0.0` keeps every granule long
   and the bitstream identical to 1.3. What is left unexplained is the level a
   non-zero `subblock_gain` produces - see the table in "Short blocks". The
   decoder's side of all four block types is complete and is exercised by the
   reference streams in `mp3_decode_test`.
13. Variable bitrate ignores the reservoir. Its frames size themselves to their
   own plan, which already answers a hard frame with a higher bitrate; borrowing
   room from earlier frames would shave a few bytes off the largest frames and
   complicate the sizing loop for no measurable gain at the rates VBR is used
   at. The constant path does use it, and `temp\det\resv_probe.dpr` measures the
   borrow it makes.

14. The last two MDCT lines are not sent. They are 21.97 and 22.05 kHz at 44.1
    kHz, and sending them was the one place where a stream this encoder writes
    came back differently from another decoder: white noise, stereo, 192 kbps
    used to decode about 0.5 percent apart from ffmpeg, with the whole of the
    difference in that top line. Dropping one line brought it to 418 LSB, dropping
    two to 1 LSB, and every count tried up to eighteen measured the same, which is
    how the two lines were cornered. The cost is 76 Hz of band edge, which is
    below what any codec at these rates keeps. Why another decoder reads those two
    coefficients differently is still unidentified - the measurement says where,
    not why - so `MP3_ENC_TOP_LINES_ZERO` in the encoder declines to send values
    two decoders disagree about, and says as much in the comment on that constant.

15. `TMP3SimdInfo.Sse2` answers about the CPU, not about the build: true means
    this processor can run the kernels, while `AsmLinked` says whether the binary
    contains them. The name reads like a build flag and was going to be renamed;
    it stays because renaming a published field breaks callers for a cosmetic
    gain, and the field comment, the summary line and this paragraph all say what
    it means. Read `AsmLinked` and `Active` together before concluding anything
    about speed.

None of these affect the file format itself; every file produced is a valid
MPEG-1 Layer III stream that other decoders read.