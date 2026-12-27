program _177_ffmpeg_miniaudio_LiveStream;

{ Live stream player on Z.FFMPEG.Player3: picture through the Z draw engine,
  sound through the Z MiniAudio port instead of BASS.

  Lazarus/LCL port of the FireMonkey demo of the same name. The source address is
  read from <exe name>_url.txt beside the executable, the run log and screenshots
  are written beside it too; nothing is opened by an absolute path. }

{$MODE DELPHI}{$H+}

uses
  Interfaces, Forms, SysUtils,
  _177_ffmpeg_miniaudio_LiveStreamFrm in '_177_ffmpeg_miniaudio_LiveStreamFrm.pas'
    {_177_ffmpeg_miniaudio_LiveStreamForm};

{$R *.res}

begin
  RequireDerivedFormResource := True;
  Application.Scaled := True;
  Application.Initialize;
  Application.CreateForm(T_177_ffmpeg_miniaudio_LiveStreamForm,
    _177_ffmpeg_miniaudio_LiveStreamForm);
  Application.Run;
end.
