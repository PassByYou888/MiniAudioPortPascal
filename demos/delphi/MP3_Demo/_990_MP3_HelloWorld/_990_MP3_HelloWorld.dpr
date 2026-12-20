program _990_MP3_HelloWorld;

{ Z.MP3 hello world, Delphi only.

  The library is the one in X:\mp3, found through the IDE's own unit search
  path, so no library path is written here or in the .dproj: the project only
  names the units. The one shared demo unit lives beside this folder and is
  named with a relative path, which is all a checkout needs.

  Switches:
    --selftest  one headless round trip, result in <exe>_run.log
    --shot      show the window, render it to <exe>_screen.png, exit }

{$I ..\..\..\..\src\MA.Define.inc}
uses
  SysUtils,
  Vcl.Forms,
  _990_MP3_HelloWorld_Frm in '_990_MP3_HelloWorld_Frm.pas' {_990_MP3_HelloWorld_Form},
  _MP3_Demo_Common in '..\_MP3_Demo_Common.pas',
  MA.MP3.Types, MA.MP3.Tables, MA.MP3.BitWriter, MA.MP3.Huffman,
  MA.MP3.Filterbank, MA.MP3.Simd, MA.MP3.Encoder, MA.MP3.Decoder, MA.MP3;

{$R *.res}

begin
  Application.Initialize;
  Application.Title := 'Z.MP3 Hello World';
  Application.CreateForm(T_990_MP3_HelloWorld_Form, _990_MP3_HelloWorld_Form);

  if DemoHasSwitch('--selftest') then
  begin
    _990_MP3_HelloWorld_Form.Headless := True;
    DemoLogReset;
    try
      if _990_MP3_HelloWorld_Form.RunSelfTest then
        Halt(0)
      else
        Halt(1);
    except
      on E: Exception do
      begin
        DemoLogLine(True, nil, 'EXCEPTION: ' + E.ClassName + ': ' + E.Message);
        Halt(2);
      end;
    end;
  end
  else if DemoHasSwitch('--shot') then
  begin
    _990_MP3_HelloWorld_Form.Show;
    Application.ProcessMessages;
    if DemoHasSwitch('--dumpui') then
      DemoDumpUi(_990_MP3_HelloWorld_Form, DemoFile('ui', '.log'));
    _990_MP3_HelloWorld_Form.SaveExitArtifacts;
    Halt(0);
  end;

  Application.Run;
end.
