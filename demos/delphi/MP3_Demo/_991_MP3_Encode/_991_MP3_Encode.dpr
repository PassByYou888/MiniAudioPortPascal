program _991_MP3_Encode;

{ Z.MP3 encoder, Delphi only. The library is the one in X:\mp3, found through
  the unit search path (the IDE's own or -U on the command line); the project
  names the units and carries no path. The one shared demo unit sits beside this
  folder and is named relatively.

    --selftest  tone -> MP3, result in <exe>_run.log
    --shot      show the window, render it to <exe>_screen.png, exit }

{$I ..\..\..\..\src\MA.Define.inc}
uses
  SysUtils,
  Vcl.Forms,
  _991_MP3_Encode_Frm in '_991_MP3_Encode_Frm.pas' {_991_MP3_Encode_Form},
  _MP3_Demo_Common in '..\_MP3_Demo_Common.pas',
  MA.MP3.Types, MA.MP3.Tables, MA.MP3.BitWriter, MA.MP3.Huffman,
  MA.MP3.Filterbank, MA.MP3.Simd, MA.MP3.Encoder, MA.MP3.Decoder, MA.MP3;

{$R *.res}

begin
  Application.Initialize;
  Application.Title := 'Z.MP3 Encoder';
  Application.CreateForm(T_991_MP3_Encode_Form, _991_MP3_Encode_Form);

  if DemoHasSwitch('--selftest') then
  begin
    _991_MP3_Encode_Form.Headless := True;
    DemoLogReset;
    try
      if _991_MP3_Encode_Form.RunSelfTest then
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
    _991_MP3_Encode_Form.Show;
    Application.ProcessMessages;
    if DemoHasSwitch('--dumpui') then
      DemoDumpUi(_991_MP3_Encode_Form, DemoFile('ui', '.log'));
    _991_MP3_Encode_Form.SaveExitArtifacts;
    Halt(0);
  end;

  Application.Run;
end.
