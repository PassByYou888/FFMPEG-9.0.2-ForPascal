unit _176_ffmpeg_miniaudio_VideoPlayerFrm;

{ Video player demo built on Z.FFMPEG.Player3, ported from the FireMonkey suite
  to Lazarus/LCL. The picture is decoded by the same library and drawn by the Z
  draw engine; the sound goes through the Z MiniAudio port, no BASS.

  Porting notes (what differs from the FMX original and why):

    * The FMX surface is a TPaintBox painted by TDrawEngineInterface_FMX. LCL
      has no Direct2D canvas, and this port draws no video behind a paint box:
      the picture is presented by the Z render engine control
      TDrawEngineLCLControl from Z.DrawEngine.LCL.Control. It owns the surface,
      we only queue the picture and ask it to render, so every pixel on screen
      comes from the Z draw engine. Same command set, same coordinates.
    * FMX layouts and an embedded TEditButton do not exist in LCL; the toolbar
      is a TPanel with aligned children, and "play/stop" is a plain TButton next
      to the edit box. The visual order of the original is kept.
    * TCompute.RunP_NP with an anonymous method cannot be used: FPC 3.2.2 has no
      anonymous methods. The worker is a plain method of the form handed to
      TCompute.RunM_NP, so it still runs on the Z compute pool.
    * Everything else follows the demo suite rules: the file played at startup
      sits beside the executable and is called <exe name>_video.mp4, the run log
      and the screenshot are written beside the executable, and no absolute path
      is ever used. "-auto:<seconds>" plays on its own and closes, "-ui" drives
      the real controls and writes one screenshot per step. }

{$MODE DELPHI}{$H+}

interface

uses
  SysUtils, Classes, Controls, Forms, Graphics, StdCtrls, ExtCtrls, ComCtrls,
  Dialogs, Windows,
  Z.Core, Z.PascalStrings, Z.Status, Z.UnicodeMixedLib,
  Z.MemoryRaster, Z.DrawEngine, Z.DrawEngine.LCL.Control,
  Z.FFMPEG, Z.FFMPEG.Player3;

type
  { Everything the worker thread publishes to the form. Written under the form's
    lock and read by the timer, so no UI object is touched off the main thread. }
  TPlayback_Info = record
    Backend: string;
    Sound_Ready: Boolean;
    Open: Boolean;
    Master: Double;      // media time the picture is paced against
    Total: Double;       // media duration in seconds, 0 = unknown
    AV: Double;          // Shown_PTS - Shown_Master of the last presented frame
    Shown: Int64;
    Dropped_Video: Int64;
    Dropped_Audio: Int64;
    Video_Queue: Integer;
    Audio_Queue: Integer;
    Silent_Frames: Int64;
    Finished: Boolean;
  end;

  T_176_ffmpeg_miniaudio_VideoPlayerForm = class(TForm)
    PanelTop: TPanel;
    lblFile: TLabel;
    btnPlay: TButton;
    chkRealtime: TCheckBox;
    pbPos: TProgressBar;
    urlEdit: TEdit;
    PanelStatus: TPanel;
    lblStatus: TLabel;
    lblRate: TLabel;
    Memo: TMemo;
    PanelInfo: TPanel;
    lblInfoTitle: TLabel;
    lblBackend: TLabel;
    lblClock: TLabel;
    lblSync: TLabel;
    lblQueue: TLabel;
    lblDrop: TLabel;
    lblSilent: TLabel;
    pb: TDrawEngineLCLControl;
    fpsTimer: TTimer;
    procedure FormCreate(Sender: TObject);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
    procedure FormDestroy(Sender: TObject);
    procedure btnPlayClick(Sender: TObject);
    procedure fpsTimerTimer(Sender: TObject);
  private
    FAutoRun_Seconds: Integer;    // -auto:<n> on the command line, 0 = off
    FAutoChanged: Boolean;
    FAutoStart_Tick: TTimeTick;
    FOpen_Tick: TTimeTick;
    { "-ui:<n>" drives the real controls (play, stop, realtime, resize) and
      writes one screenshot per step, so the layout and the player can be
      reviewed without a person at the keyboard. }
    FUi_Mode: Boolean;
    FUi_Step: Integer;
    FUi_Step_Tick: TTimeTick;
    FMedia_File: string;
    FVideo_Width, FVideo_Height: Single;
    FRealtime_Requested: Boolean;
    FInfo: TPlayback_Info;
    FStatus_Queue: TStringList;
    FLast_Status: string;
    procedure DoStatus_backcall(Text_: SystemString; const ID: Integer);
    procedure Flush_Status_Queue;
    procedure Refresh_Info;
    procedure Publish_Info(const Value_: TPlayback_Info);
    procedure Snapshot_Info(out Value_: TPlayback_Info);
    procedure Render_Surface;
    procedure Ui_Step_Tick;
    { The worker: runs on the Z compute pool, never touches a control. }
    procedure Player_Work;
    { Writes <exe>_run.log and <exe>_screen.png beside the executable. }
    function Exe_Dir: string;
    function Artifact_Prefix: string;
    procedure Save_Run_Log;
    procedure Save_Window_Png(const FileName: string);
  public
    raster: TRaster;
    Activted: Boolean;
    destructor Destroy; override;
  end;

var
  _176_ffmpeg_miniaudio_VideoPlayerForm: T_176_ffmpeg_miniaudio_VideoPlayerForm;

implementation

{$R *.lfm}

const
  { How much video is decoded ahead before the loop starts presenting, and how
    far the sound may lead before decoding pauses. Same policy the headless
    Player3 test uses, which is why it is kept in one place here. }
  C_Video_Queue_Low = 2;
  C_Video_Queue_High = 30;
  C_Audio_Lead_High = 0.5;
  { Not declared in this RTL's Windows unit: keep a layered window in the copy
    (needed when the window is overlapped by another one). }
  C_CAPTUREBLT = $40000000;

{ ---------------------------------------------------------------------- }
{ Small helpers                                                           }
{ ---------------------------------------------------------------------- }

{ The folder of the executable, with the trailing backslash. Every file this
  demo reads or writes is resolved against it: the exe and its files can be
  copied anywhere together and still find each other. }
function T_176_ffmpeg_miniaudio_VideoPlayerForm.Exe_Dir: string;
begin
  Result := ExtractFilePath(ParamStr(0));
end;

function T_176_ffmpeg_miniaudio_VideoPlayerForm.Artifact_Prefix: string;
begin
  Result := Exe_Dir + ChangeFileExt(ExtractFileName(ParamStr(0)), '');
end;

procedure T_176_ffmpeg_miniaudio_VideoPlayerForm.DoStatus_backcall(Text_: SystemString; const ID: Integer);
begin
  { Called from the worker thread: buffer the line, the timer puts it on screen. }
  LockObject(self);
  try
      FStatus_Queue.Add(Text_);
  finally
      UnLockObject(self);
  end;
end;

{ ---------------------------------------------------------------------- }
{ Life cycle                                                              }
{ ---------------------------------------------------------------------- }

procedure T_176_ffmpeg_miniaudio_VideoPlayerForm.FormCreate(Sender: TObject);
var
  s: string;
begin
  FStatus_Queue := TStringList.Create;
  FLast_Status := '';
  FillChar(FInfo, SizeOf(FInfo), 0);
  FRealtime_Requested := False;
  FVideo_Width := 0;
  FVideo_Height := 0;

  { Anchors place every child on a resize, and that is all that is wanted: an
    auto scroll bar would show up for a moment on every shrink and then eat 17
    pixels off the client area, clipping the info column. The .lfm carries the
    property, and the note has to live here: a brace comment in the .lfm is
    read by the form resource compiler as a property set and the whole file is
    rejected ("Wrong token type: Symbol expected"). }
  AutoScroll := False;

  raster := NewRaster();
  Activted := False;

  AddDoStatusHook(self, DoStatus_backcall);
  if not Z.FFMPEG.FFMPEGOK then
      DoStatus('Z.FFMPEG init failed')
  else
      DoStatus('Z.FFMPEG inited');

  { Startup media: <exe name>_video.mp4 beside the executable. The historical
    file name stays accepted so an existing deployment keeps working. }
  FMedia_File := Exe_Dir + ChangeFileExt(ExtractFileName(ParamStr(0)), '') + '_video.mp4';
  if not FileExists(FMedia_File) then
      FMedia_File := Exe_Dir + 'young_girl_and_song.mp4';
  urlEdit.Text := FMedia_File;

  { Unattended run: "-auto:<seconds>" presses play once the window is up,
    closes itself when the time is over and leaves the log and a screenshot
    beside the executable. }
  FAutoRun_Seconds := 0;
  FAutoChanged := False;
  FAutoStart_Tick := 0;
  FUi_Mode := False;
  FUi_Step := 0;
  FUi_Step_Tick := 0;
  FOpen_Tick := GetTimeTick;
  s := ParamStr(1);
  if SameText(Copy(s, 1, 6), '-auto:') then
      FAutoRun_Seconds := umlStrToInt(Copy(s, 7, MaxInt), 0)
  else if SameText(Copy(s, 1, 3), '-ui') then
      FUi_Mode := True;
end;

destructor T_176_ffmpeg_miniaudio_VideoPlayerForm.Destroy;
begin
  Activted := False;
  { Bounded wait: a stuck network or audio call must not turn closing into a
    process that never exits. }
  try
      while (TCompute.TotalTask > 0) and (GetTimeTick - FOpen_Tick < 5000) do
          CheckThread(10);
  except
  end;
  RemoveDoStatusHook(self);
  DisposeObject(raster);
  raster := nil;
  { The surface belongs to the engine control on the form, so there is nothing to
    free here: the control releases its own rasterization. }
  DisposeObject(FStatus_Queue);
  FStatus_Queue := nil;
  inherited Destroy;
end;

{ ---------------------------------------------------------------------- }
{ Playback                                                                }
{ ---------------------------------------------------------------------- }

procedure T_176_ffmpeg_miniaudio_VideoPlayerForm.btnPlayClick(Sender: TObject);
begin
  if Activted then
    begin
      { Second press stops the worker; it clears the surface on its way out. }
      Activted := False;
      exit;
    end;

  if not Z.FFMPEG.FFMPEGOK then
      exit;

  FMedia_File := urlEdit.Text;
  FVideo_Width := pb.ClientWidth;
  FVideo_Height := pb.ClientHeight;
  FillChar(FInfo, SizeOf(FInfo), 0);
  Activted := True;
  { The worker runs on the Z compute pool. RunM_NP takes a plain method of an
    object, which is what replaces the anonymous method of the FMX original. }
  TCompute.RunM_NP(Player_Work);
end;

{ The decoding and presentation loop. One iteration is one scheduling decision:
  read a frame, or present one if the clock says a frame is due. Nothing here
  touches the user interface; the info record is published under the lock. }
procedure T_176_ffmpeg_miniaudio_VideoPlayerForm.Player_Work;
var
  player: TFFMPEG_Player_Extract_Tool;
  sync: TFFMPEG_Player_Sync_Tool3;
  state: TDecode_State;
  info: TPlayback_Info;
  eof, presented: Boolean;
  shown: Int64;
begin
  DoStatus('Player3 play %s', [FMedia_File]);
  player := TFFMPEG_Player_Extract_Tool.Create(FMedia_File);
  if not player.Ready then
    begin
      DoStatus('cannot open %s', [FMedia_File]);
      DisposeObject(player);
      Activted := False;
      exit;
    end;

  sync := TFFMPEG_Player_Sync_Tool3.Create(player, FVideo_Width, FVideo_Height);
  FillChar(info, SizeOf(info), 0);
  info.Open := True;
  info.Total := player.VideoTotal;
  if info.Total <= 0 then
      info.Total := player.AudioTotal;
  { Prepare opens the MiniAudio device; it also tells us which backend the
    machine actually gave us (WASAPI here, Null on a machine without a
    playback device). }
  if sync.AudioTrans.Ready then
      sync.AudioTrans.Prepare;
  info.Sound_Ready := sync.AudioTrans.Sound_Ready;
  info.Backend := sync.AudioTrans.Backend;
  if info.Backend = '' then
      info.Backend := 'none';
  Publish_Info(info);
  DoStatus('picture %dx%d, sound ready=%s, backend=%s',
    [player.Width, player.Height, BoolToStr(info.Sound_Ready, True), info.Backend]);

  eof := False;
  shown := 0;
  while Activted do
    begin
      if sync.RealTimeMode <> FRealtime_Requested then
          sync.RealTimeMode := FRealtime_Requested;

      { Realtime mode keeps no backlog at all: decode only when the queue is
        empty, otherwise present. Normal mode decodes while the video queue is
        short or the sound is less than half a second ahead. }
      if (not eof) and ((sync.Raster_Frag_Order.Num <= 0) or
        ((not sync.RealTimeMode) and
        ((sync.Raster_Frag_Order.Num < C_Video_Queue_Low) or
        ((sync.Audio_Lead_Seconds < C_Audio_Lead_High) and
        (sync.Raster_Frag_Order.Num < C_Video_Queue_High))))) then
        begin
          state := player.ReadAndDecodeFrame;
          case state of
            dsVideo: sync.Process(player.Current_Video);
            dsAudio: sync.Process(player.Current_Audio);
            dsError: eof := True;
          end;
        end
      else
        begin
          { Present one frame if the clock says one is due. Update writes into
            the shared raster, so the paint side is locked out. }
          presented := False;
          LockObject(raster);
          try
              presented := sync.Update(raster);
              if presented then
                  raster.Update;
          finally
              UnLockObject(raster);
          end;
          if presented then
              inc(shown);
          info.Open := True;
          { Realtime mode has no clock: the position is the media time of the
            frame on screen. }
          if sync.RealTimeMode then
              info.Master := sync.Shown_PTS
          else
              info.Master := sync.Master_Seconds;
          info.AV := sync.Shown_PTS - sync.Shown_Master;
          info.Shown := shown;
          info.Dropped_Video := sync.Dropped_Video_Frames;
          info.Dropped_Audio := sync.Dropped_Audio_Fragments;
          info.Video_Queue := sync.Raster_Frag_Order.Num;
          info.Audio_Queue := sync.Audio_Frag_Order.Num;
          info.Silent_Frames := sync.AudioTrans.Silent_Frames;
          Publish_Info(info);
          if eof and (sync.Raster_Frag_Order.Num <= 0) then
              break;
        end;
      TCompute.Sleep(1);
    end;

  info.Finished := True;
  info.Video_Queue := 0;
  info.Audio_Queue := 0;
  Publish_Info(info);
  DoStatus('play done: shown=%d dropped video=%d audio=%d silent frames=%d',
    [info.Shown, info.Dropped_Video, info.Dropped_Audio, info.Silent_Frames]);

  LockObject(raster);
  try
      raster.Reset;
  finally
      UnLockObject(raster);
  end;
  DisposeObject(sync);
  DisposeObject(player);
  Activted := False;
end;

procedure T_176_ffmpeg_miniaudio_VideoPlayerForm.Publish_Info(const Value_: TPlayback_Info);
begin
  LockObject(self);
  try
      FInfo := Value_;
  finally
      UnLockObject(self);
  end;
end;

procedure T_176_ffmpeg_miniaudio_VideoPlayerForm.Snapshot_Info(out Value_: TPlayback_Info);
begin
  LockObject(self);
  try
      Value_ := FInfo;
  finally
      UnLockObject(self);
  end;
end;

{ ---------------------------------------------------------------------- }
{ Presentation                                                            }
{ ---------------------------------------------------------------------- }

{ One frame on screen, done by the Z draw engine only: the engine control owns the
  surface, BeginFrame sizes it to the control, the picture is queued, Render
  executes the queue into the surface and asks the control to repaint itself.
  No paint box and no canvas drawing on our side. }
procedure T_176_ffmpeg_miniaudio_VideoPlayerForm.Render_Surface;
begin
  if raster = nil then
      exit;
  if (pb.ClientWidth < 1) or (pb.ClientHeight < 1) then
      exit;
  pb.BeginFrame;
  { Clear first: the surface keeps its pixels between frames, and a 16:9 picture
    inside a taller box only covers part of it. Without this the bars would keep
    the previous frame and the window would show ghosting after a resize. }
  pb.Engine.FillBox(pb.Engine.ScreenRectV2, DEColor(0, 0, 0, 1));
  LockObject(raster);
  try
      { A frame that has just been reset (stop pressed) must not be shown as a
        stretched single pixel: skip the copy and leave the black clear. }
      if (raster.Width > 0) and (raster.Height > 0) then
          pb.Engine.FitDrawPicture(raster, raster.BoundsRectV2,
            pb.Engine.ScreenRectV2, 1.0);
  finally
      UnLockObject(raster);
  end;
  pb.Render;
end;

procedure T_176_ffmpeg_miniaudio_VideoPlayerForm.Flush_Status_Queue;
var
  i: Integer;
  s: string;
begin
  LockObject(self);
  try
      if FStatus_Queue.Count > 0 then
        begin
          Memo.Lines.BeginUpdate;
          try
              for i := 0 to FStatus_Queue.Count - 1 do
                  Memo.Lines.Add(FStatus_Queue[i]);
          finally
              Memo.Lines.EndUpdate;
          end;
          FLast_Status := FStatus_Queue[FStatus_Queue.Count - 1];
          FStatus_Queue.Clear;
          { Keep the memo bounded: a long run must not turn the log into a
            memory leak. }
          while Memo.Lines.Count > 400 do
              Memo.Lines.Delete(0);
        end;
  finally
      UnLockObject(self);
  end;
  if FLast_Status <> '' then
      lblStatus.Caption := FLast_Status;
  s := lblStatus.Caption;
  if Length(s) > 96 then
      lblStatus.Caption := Copy(s, 1, 96) + '...';
end;

procedure T_176_ffmpeg_miniaudio_VideoPlayerForm.Refresh_Info;
var
  info: TPlayback_Info;
  rate: Double;
begin
  Snapshot_Info(info);

  if not info.Open then
    begin
      lblBackend.Caption := 'backend: waiting';
      lblClock.Caption := 'audio clock: -';
      lblSync.Caption := 'sync: -';
      lblQueue.Caption := 'queue: -';
      lblDrop.Caption := 'dropped: -';
      lblSilent.Caption := 'silent: -';
      lblRate.Caption := '';
      pbPos.Position := 0;
      exit;
    end;

  if info.Finished then
    begin
      lblClock.Caption := 'audio clock: stopped';
      lblSync.Caption := Format('a/v error: last %.1f ms', [info.AV * 1000]);
      lblQueue.Caption := 'queue: -';
      lblRate.Caption := '';
      pbPos.Position := 0;
      exit;
    end;

  lblBackend.Caption := Format('backend: %s', [info.Backend]);
  if FRealtime_Requested then
    begin
      lblClock.Caption := Format('media time: %.3f s', [info.Master]);
      lblSync.Caption := 'a/v error: n/a (realtime)';
    end
  else
    begin
      if info.Sound_Ready then
          lblClock.Caption := Format('audio clock: %.3f s', [info.Master])
      else
          lblClock.Caption := Format('wall clock: %.3f s', [info.Master]);
      lblSync.Caption := Format('a/v error: %.1f ms', [info.AV * 1000]);
    end;
  lblQueue.Caption := Format('queue: video %d / audio %d', [info.Video_Queue, info.Audio_Queue]);
  lblDrop.Caption := Format('dropped: video %d / audio %d', [info.Dropped_Video, info.Dropped_Audio]);
  lblSilent.Caption := Format('silent frames: %d', [info.Silent_Frames]);
  if info.Total > 0 then
      lblRate.Caption := Format('%.2f / %.2f s', [info.Master, info.Total])
  else
      lblRate.Caption := Format('%.2f s', [info.Master]);

  if info.Total > 0 then
    begin
      rate := info.Master / info.Total * 100;
      if rate < 0 then
          rate := 0;
      if rate > 100 then
          rate := 100;
      pbPos.Position := Round(rate);
    end
  else
      pbPos.Position := 0;
end;

{ ---------------------------------------------------------------------- }
{ Timer: one tick does presentation, status, and the unattended driving    }
{ ---------------------------------------------------------------------- }

procedure T_176_ffmpeg_miniaudio_VideoPlayerForm.fpsTimerTimer(Sender: TObject);
begin
  Render_Surface;
  Flush_Status_Queue;
  Refresh_Info;

  { The checkbox is read here, on the main thread, and handed to the worker as
    a plain flag. }
  FRealtime_Requested := chkRealtime.Checked;

  if FUi_Mode then
    begin
      Ui_Step_Tick;
      exit;
    end;

  if FAutoRun_Seconds <= 0 then
      exit;
  if (not FAutoChanged) and (GetTimeTick - FOpen_Tick > 800) then
    begin
      FAutoChanged := True;
      FAutoStart_Tick := GetTimeTick;
      DoStatus('auto run: starting playback of %s', [FMedia_File]);
      btnPlayClick(nil);
    end
  else if FAutoChanged and (Int64(GetTimeTick) - Int64(FAutoStart_Tick) >
    Int64(FAutoRun_Seconds) * 1000) then
      Close;
end;

{ Drives the real controls for a self test: play, screenshot, stop, realtime,
  play, screenshot, resize, screenshot, close. }
procedure T_176_ffmpeg_miniaudio_VideoPlayerForm.Ui_Step_Tick;
var
  info: TPlayback_Info;
  elapsed: TTimeTick;
begin
  elapsed := GetTimeTick - FUi_Step_Tick;
  case FUi_Step of
    0:
      if GetTimeTick - FOpen_Tick > 900 then
        begin
          DoStatus('ui step 1: press play, window %dx%d, client %dx%d',
            [Width, Height, ClientWidth, ClientHeight]);
          DoStatus('ui step 1: screen %dx%d, monitor work %dx%d at %d,%d',
            [Screen.Width, Screen.Height,
            Screen.Monitors[0].WorkareaRect.Right - Screen.Monitors[0].WorkareaRect.Left,
            Screen.Monitors[0].WorkareaRect.Bottom - Screen.Monitors[0].WorkareaRect.Top,
            Screen.Monitors[0].WorkareaRect.Left, Screen.Monitors[0].WorkareaRect.Top]);
          btnPlayClick(nil);
          FUi_Step := 1;
          FUi_Step_Tick := GetTimeTick;
        end;
    1:
      if elapsed > 3000 then
        begin
          Snapshot_Info(info);
          Save_Window_Png(Artifact_Prefix + '_ui_1_playing.png');
          DoStatus('ui step 2: playing at %.3f s, a/v %.1f ms, dropped %d/%d -> screenshot 1',
            [info.Master, info.AV * 1000, info.Dropped_Video, info.Dropped_Audio]);
          DoStatus('ui step 2: window %dx%d, client %dx%d',
            [Width, Height, ClientWidth, ClientHeight]);
          btnPlayClick(nil);
          FUi_Step := 2;
          FUi_Step_Tick := GetTimeTick;
        end;
    2:
      if elapsed > 800 then
        begin
          Save_Window_Png(Artifact_Prefix + '_ui_2_stopped.png');
          DoStatus('ui step 3: stopped -> screenshot 2, realtime mode on');
          chkRealtime.Checked := True;
          btnPlayClick(nil);
          FUi_Step := 3;
          FUi_Step_Tick := GetTimeTick;
        end;
    3:
      if elapsed > 3000 then
        begin
          Snapshot_Info(info);
          Save_Window_Png(Artifact_Prefix + '_ui_3_realtime.png');
          DoStatus('ui step 4: realtime at %.3f s, a/v %.1f ms -> screenshot 3, resize',
            [info.Master, info.AV * 1000]);
          Width := 1320;
          Height := 860;
          FUi_Step := 4;
          FUi_Step_Tick := GetTimeTick;
        end;
    4:
      if elapsed > 1500 then
        begin
          Save_Window_Png(Artifact_Prefix + '_ui_4_resized.png');
          DoStatus('ui step 5: window %dx%d -> screenshot 4, stop and close',
            [Width, Height]);
          btnPlayClick(nil);
          FUi_Step := 5;
          FUi_Step_Tick := GetTimeTick;
        end;
    5:
      if elapsed > 600 then
        begin
          FUi_Step := 6;
          Close;
        end;
  end;
end;

procedure T_176_ffmpeg_miniaudio_VideoPlayerForm.FormClose(Sender: TObject;
  var Action: TCloseAction);
var
  t0: TTimeTick;
begin
  { The picture exists in the window only while playback runs, so the
    screenshot goes first, then the worker is stopped and the log is written
    with all of its closing lines. }
  try
      Save_Window_Png(Artifact_Prefix + '_screen.png');
  except
      on e: Exception do
          DoStatus('could not write the screenshot: %s', [e.Message]);
  end;
  Activted := False;
  t0 := GetTimeTick;
  while (TCompute.TotalTask > 0) and (GetTimeTick - t0 < 3000) do
      CheckThread(5);
  { One more pump so the worker's last lines reach the memo. }
  CheckThread(10);
  Flush_Status_Queue;
  Save_Run_Log;
end;

procedure T_176_ffmpeg_miniaudio_VideoPlayerForm.Save_Run_Log;
begin
  try
      Memo.Lines.SaveToFile(Artifact_Prefix + '_run.log');
  except
      on e: Exception do
          DoStatus('could not write the run log: %s', [e.Message]);
  end;
end;

{ Copies the window into a PNG. TWinControl.PaintTo cannot be used: the picture
  lives in the surface bitmap under the paint box, and a control paint leaves the
  rest of the window out. PrintWindow on a composited window comes back without
  the accelerators, so the pixels are taken from the screen itself, which is
  exactly where the user looks at them. }
procedure T_176_ffmpeg_miniaudio_VideoPlayerForm.Save_Window_Png(const FileName: string);
var
  Wnd: HWND;
  R: TRect;
  W, H: Integer;
  DC, MemDC: HDC;
  Bmp: HBITMAP;
  Old: HGDIOBJ;
  Info: TBitmapInfo;
  Bits: Pointer;
  Chunk: DWORD;
  Picture: TRaster;
  x, y: Integer;
  srcRow, dstRow: PLongWord;
  v: DWORD;
begin
  Wnd := Handle;
  if Wnd = 0 then
      exit;
  SetForegroundWindow(Wnd);
  GetWindowRect(Wnd, R);
  W := R.Right - R.Left;
  H := R.Bottom - R.Top;
  DoStatus('capture %s: rect %d,%d %dx%d', [ExtractFileName(FileName), R.Left, R.Top, W, H]);
  if (W <= 0) or (H <= 0) then
      exit;

  ZeroMemory(@Info, SizeOf(Info));
  Info.bmiHeader.biSize := SizeOf(TBitmapInfoHeader);
  Info.bmiHeader.biWidth := W;
  Info.bmiHeader.biHeight := -H; // top-down
  Info.bmiHeader.biPlanes := 1;
  Info.bmiHeader.biBitCount := 32;
  Info.bmiHeader.biCompression := BI_RGB;

  DC := GetDC(0);
  MemDC := CreateCompatibleDC(DC);
  Bmp := CreateCompatibleBitmap(DC, W, H);
  Old := SelectObject(MemDC, Bmp);
  try
      BitBlt(MemDC, 0, 0, W, H, DC, R.Left, R.Top, SRCCOPY or C_CAPTUREBLT);
      Chunk := DWORD(W) * DWORD(H) * 4;
      Bits := GetMemory(Chunk);
      try
          if GetDIBits(MemDC, Bmp, 0, H, Bits, Info, DIB_RGB_COLORS) <> 0 then
            begin
              Picture := NewRaster();
              try
                  Picture.SetSize(W, H);
                  for y := 0 to H - 1 do
                    begin
                      srcRow := PLongWord(NativeUInt(Bits) + NativeUInt(y) * DWord(W) * 4);
                      dstRow := PLongWord(NativeUInt(Picture.Bits) + NativeUInt(y) * DWord(W) * 4);
                      for x := 0 to W - 1 do
                        begin
                          { The DIB is BGRA and so is the Z raster in memory
                            (verified: RColor(255,0,0) stores 00 00 FF FF), so
                            the four bytes are copied as they are. Only the
                            alpha byte is forced: a DIB copy often carries zero. }
                          v := srcRow^;
                          dstRow^ := v or $FF000000;
                          inc(srcRow);
                          inc(dstRow);
                        end;
                    end;
                  Picture.SaveToFile(FileName);
              finally
                  DisposeObject(Picture);
              end;
            end;
      finally
          FreeMemory(Bits);
      end;
  finally
      SelectObject(MemDC, Old);
      DeleteObject(Bmp);
      DeleteDC(MemDC);
      ReleaseDC(0, DC);
  end;
end;

{ No form-level OnDestroy handler in the .lfm: Destroy above releases the Z
  objects in a defined order. }
procedure T_176_ffmpeg_miniaudio_VideoPlayerForm.FormDestroy(Sender: TObject);
begin
end;

initialization
  { Z.DrawEngine.LCL.Control registers its components for the editor but not for
    the class registry, and the .lfm names the class directly, so stream it here.
    Qualified: FPC's Windows unit also has a RegisterClass(TSomeWindowClass). }
  Classes.RegisterClass(TDrawEngineLCLControl);
end.
