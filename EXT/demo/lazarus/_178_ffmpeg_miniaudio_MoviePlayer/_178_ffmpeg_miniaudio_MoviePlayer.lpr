program _178_ffmpeg_miniaudio_MoviePlayer;

{ Movie player on Z.FFMPEG.Player3: picture through the Z draw engine, sound
  through the Z MiniAudio port instead of BASS.

  Lazarus/LCL port of the FireMonkey demo of the same name. The film to open is
  read from <exe name>_media.txt beside the executable, the run log and the
  screenshots are written beside it too; nothing is opened by an absolute path. }

{$MODE DELPHI}{$H+}

uses
  Interfaces, Forms, SysUtils,
  _178_ffmpeg_miniaudio_MoviePlayerFrm in '_178_ffmpeg_miniaudio_MoviePlayerFrm.pas'
    {_178_ffmpeg_miniaudio_MoviePlayerForm};

{$R *.res}

begin
  RequireDerivedFormResource := True;
  Application.Scaled := True;
  Application.Initialize;
  Application.CreateForm(T_178_ffmpeg_miniaudio_MoviePlayerForm,
    _178_ffmpeg_miniaudio_MoviePlayerForm);
  Application.Run;
end.
