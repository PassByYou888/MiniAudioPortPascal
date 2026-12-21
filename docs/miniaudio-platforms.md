# Platform matrix

What has actually been built and run for this port, on which machine, with which
compiler. "Compile" means the code builds; "run" means the binaries were executed
on that operating system and the test asserted on the result.

## Verified runs

- **This workstation** — OS: Windows 11; Compiler: Delphi 13 (dcc32 / dcc64); Device backend: WASAPI, WinMM; Result: 34 lanes PASS (`build/run_tests.ps1`)
- **This workstation** — OS: Windows 11; Compiler: FPC 3.2.2 (x86_64-win64); Device backend: WASAPI, WinMM; Result: 14 FPC lanes PASS (same script)
- **192.168.2.90** — OS: Debian 13.7 x86_64; Compiler: FPC 3.2.2; Device backend: ALSA; Result: 19/19 smoke PASS, `probe_alsa` 8/8 PASS
- **192.168.2.90** — OS: Debian 13.7 x86_64; Compiler: Delphi 13 `dcclinux64`; Device backend: ALSA; Result: 19/19 smoke PASS (same binaries built by dcc, see the Delphi section)
- **192.168.2.105** — OS: FreeBSD 15.1 amd64; Compiler: FPC 3.2.3; Device backend: Null (no Apple/ALSA frameworks); Result: 19/19 smoke PASS
- **zfys-Mac-mini (192.168.2.146)** — OS: macOS 10.13.6 x86_64; Compiler: FPC 3.2.0; Device backend: CoreAudio; Result: 19/19 smoke PASS, `probe_coreaudio` 8/8 PASS

Compile-only targets (no hardware here): the two iOS targets (iossimarm64,
iosdevice64) and the two Android targets as far as *runtime* goes. Android is no
longer compile-only - `msbuild` produces a signed APK
(`test\android\README.md`), the APK installs and starts on an API 30 x86_64
emulator, and AAudio is present on that image - but the Delphi 13 RTL aborts while
entering `ANativeActivity_onCreate`, before the Pascal program body runs, so the
AAudio backend still has no on-device runtime evidence. A blank FMX application
crashes at the same instruction, on both `arm64-v8a` and `armeabi-v7a`, which puts
the fault in the RTL/native-bridge combination rather than in `Z.MiniAudio.*`.
The Delphi compile matrix (`build/compile_matrix.ps1`) covers nine targets and
stays 9/9 PASS: win32, win64, linux64, android, android64, osx64, osxarm64,
iossimarm64, iosdevice64.

The CoreAudio probe on the Mac pinned the backend, enumerated one playback device
("Built-in Output", 44100 Hz, 2 ch), opened it, drove the render callback for two
seconds and counted 75 271 to 89 607 frames per run at 512 frames per callback,
peak 0.1500, then stopped. At 512 frames per callback and 44.1 kHz the callback
rate implies real time playback; the low end of that range is the HAL's start
latency, which lands inside the two second window. A second, unpinned context
reports `CoreAudio` as well, so automatic backend selection is exercised too, not
just the pinned path.

The ALSA probe on Debian did the same against a `null` PCM, which does not block,
so the pump ran faster than real time (about 3.9x); the assertion there is "at
least real time" rather than a two-sided window.

## Building on FPC + Unix

`cthreads` must be the first unit of the program, otherwise the RTL's pthread
synchronisation layer is never initialised and every `TEvent`, `TSimpleEvent` and
`TThread` fails with `ESyncObjectException: Failed to create OS basic event`.
Every `.dpr` under `test` therefore begins with:

```pascal
uses
  {$IFDEF FPC}{$IFDEF UNIX}cthreads,{$ENDIF}{$ENDIF}
  ...
```

The double guard matters: Delphi also defines `UNIX` for the Linux target, and
`cthreads` does not exist there.

Run a test from its own directory, because `DataDir` is derived from
`ParamStr(0)`:

```sh
cd <repo>
fpc -Mdelphi -O2 -Fu. -FUtest/<name>/lnx -FEtest/<name> test/<name>/<name>.dpr
cd test/<name> && ./<name>
```

## Building on FPC + Darwin

Two things are needed on top of the command above.

1. `-WM10.11` (or higher). FPC defaults to a 10.5 deployment target, and Apple
   marks `AudioUnitUninitialize`, `AudioComponentFindNext` and friends as hidden
   below 10.11, so the link fails with `_AudioUnitUninitialize, referenced from ...`
   even though the framework is on the link line. `-WM10.11` sets the deployment
   target and the symbols resolve.
2. `{$LINKFRAMEWORK AudioToolbox}` / `CoreAudio` / `CoreFoundation` in
   `Z.MiniAudio.Backend.CoreAudio.pas` under `{$IFDEF FPC}`. Delphi attaches a
   dylib path to each `external` declaration; FPC has no equivalent and needs the
   frameworks on the link line. Without it the link stops at the same undefined
   symbols.

```sh
fpc -Mdelphi -O2 -WM10.11 -Fu. -FUout_mac -FEtest/<name> test/<name>/<name>.dpr
```

`-WM10.11` also works for the Delphi-produced binaries if they are ever built
outside the IDE.

## Building on Delphi

`build/compile_matrix.ps1` drives `dcc32`, `dcc64`, `dcclinux64`, `dccaarm`,
`dccaarm64`, `dccosx64`, `dccosxarm64`, `dcciossimarm64`, `dcciosarm64` against
`Z.MiniAudio.pas` with the unit output directed into `test\_matrix\<target>` so the
source tree stays clean.

Delphi's Linux64 target does link, as long as the linker can see the runtime
libraries it asks for. `-O<path>` ("external object and library directories") is
the switch that reaches `ld-linux.exe`; the Delphi platform SDK that normally
supplies these files is not installed here, so they are assembled by hand:

- **`librtlhelper.a`, `librtlhelper_PIC.a`** — `$(BDS)\lib\linux64\release`
- **`libgcc_s.so`, `libc.so`, `libm.so`, `libpthread.so`, `libdl.so`** — the target distro's `*.so.N`, copied under the unsuffixed name
- **`libasound.so.2` **and** `asound.so.2`** — the target distro (the ALSA unit names the SONAME literally, so the bare name is what `ld` opens)

```powershell
dcclinux64 -B -Q -NSSystem -U<repo> -U"<BDS>\lib\linux64\release" `
  -O<libdir> -E<outdir> -NU<outdir>\dcu <test>.dpr
```

Tarballed, copied to Debian 13.7 (glibc 2.41) and executed from inside each test
directory, all 19 smoke tests pass, so the Delphi-produced ELF is not just
linkable but runs. Android now links **and packages** through `msbuild` alone:
`test\android\README.md` documents the full APK pipeline (manifest template,
`EnabledSysJars`, deploy metadata, `Deploy` target, ICU shim) and the resulting
`MiniAudioAndroidTest-arm64.apk` / `-arm32.apk`. Running that APK on an emulator
is blocked by the Delphi RTL, not by this library - see the note at the end of
this section. The APK is also the first host that displays its own transcript
(memo + worker thread), which is what exposes the `Application.MainForm` rule that
kept the earlier build on the phone's launch screen: `TForm.CreateNew(Application)`
never becomes the main form, `Application.CreateForm` does.

Two portability findings came out of running the Delphi binaries on Linux, both
in the test harness rather than the library: `DataDir` derived paths must be built
with `PathDelim` instead of `\`, because the Delphi Linux RTL treats a backslash
as an ordinary character in a file name while FPC on Unix happens to accept it,
and the ALSA SONAME has to be present under its bare name for the Delphi linker.

## ALSA on a machine without a sound card

Debian 13.7 ships `libasound.so.2` but no development symlink. Two steps make the
backend usable headless:

```sh
sudo ln -sf /lib/x86_64-linux-gnu/libasound.so.2 /usr/lib/x86_64-linux-gnu/libasound.so
printf 'pcm.!default { type null }\nctl.!default { type null }\n' > ~/.asoundrc
```

With that, `ma_context_init` pins ALSA, enumerates the PipeWire and `default`
endpoints, and a device can be initialised, started and stopped.
