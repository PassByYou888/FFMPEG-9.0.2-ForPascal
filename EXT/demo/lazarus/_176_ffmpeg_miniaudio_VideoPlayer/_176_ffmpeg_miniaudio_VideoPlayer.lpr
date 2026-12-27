program _176_ffmpeg_miniaudio_VideoPlayer;

{ Video player on Z.FFMPEG.Player3: picture through the Z draw engine, sound
  through the Z MiniAudio port instead of BASS.

  Lazarus/LCL port of the FireMonkey demo of the same name. Media rules of the
  demo suite: the file that is played lives beside the executable and is called
  <exe name>_video.mp4; nothing is ever opened by an absolute path. }

{$MODE DELPHI}{$H+}

uses
  Interfaces, Forms, SysUtils, Dialogs,
  _176_ffmpeg_miniaudio_VideoPlayerFrm in '_176_ffmpeg_miniaudio_VideoPlayerFrm.pas'
    {_176_ffmpeg_miniaudio_VideoPlayerForm};

{$R *.res}

begin
  RequireDerivedFormResource := True;
  Application.Scaled := True;
  Application.Initialize;
  Application.CreateForm(T_176_ffmpeg_miniaudio_VideoPlayerForm,
    _176_ffmpeg_miniaudio_VideoPlayerForm);
  Application.Run;
end.
