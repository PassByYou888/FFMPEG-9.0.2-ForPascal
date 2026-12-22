unit _177_ffmpeg_miniaudio_LiveStreamFrm;

{ Live stream player built on Z.FFMPEG.Player3, ported from the FireMonkey suite
  to Lazarus/LCL. The picture is decoded by the same library and drawn by the Z
  software rasterizer, the sound goes through the Z MiniAudio port.

  This demo exists for the part of Player3 that a file can never exercise: a
  source that stalls, dies and comes back. It shows the three numbers that prove
  the picture and the sound still agree after such an event - the media clock,
  the a/v error of the last presented frame and the drift of the sound fragment
  that arrived last.

  Porting notes (what differs from the FMX original and why):

    * FMX draws through TDrawEngineInterface_FMX and DrawPool. LCL has no such
      canvas, and this port does not draw video behind a paint box: the picture
      is presented by the Z render engine control TDrawEngineLCLControl from
      Z.DrawEngine.LCL.Control. It owns the surface, we queue the picture and ask
      it to render, so every pixel on screen comes from the Z draw engine. The
      command set and the coordinates are the same as in the FMX demo.
    * FMX layouts and an embedded TEditButton do not exist in LCL; the toolbar is
      a TPanel with anchored children and "play/stop" is a plain TButton left of
      the address box, which is the order the FMX demo shows on screen.
    * TCompute.RunP_NP with an anonymous method is not available: FPC 3.2.2 has
      no anonymous methods. The worker is a method of the form handed to
      TCompute.RunM_NP, so it still runs on the Z compute pool.
    * The run log is appended and flushed line by line (FMX version did the same):
      a log written only at close tells nothing about a run that hangs.

  Media rules of the demo suite: the source address is read from
  <exe name>_url.txt beside the executable (first non-empty line), the run log
  and the screenshots are written beside the executable. Nothing is opened by an
  absolute path.

  Command line: "-auto:<seconds>" starts playback on its own and closes itself;
  "-ui" drives the real controls and writes one screenshot per step. }

{$MODE DELPHI}{$H+}

interface

uses
  SysUtils, Classes, Controls, Forms, Graphics, StdCtrls, ExtCtrls, ComCtrls,
  Dialogs, Windows,
  { TLMessage lives in Messages under Delphi and in LMessages under FPC/LCL. }
  {$IFDEF FPC}LMessages{$ELSE}Messages{$ENDIF},
  Z.Core, Z.PascalStrings, Z.Status, Z.UnicodeMixedLib,
  Z.MemoryRaster, Z.DrawEngine, Z.DrawEngine.LCL.Control,
  Z.FFMPEG, Z.FFMPEG.Player3;

type
  { What the worker publishes to the form. Written under the form's lock and read
    by the timer, so no UI object is ever touched off the main thread. }
  TLive_Info = record
    Backend: string;
    Sound_Ready: Boolean;
    Live: Boolean;
    Open: Boolean;
    Anchored: Boolean;
    Master: Double;        // media time the picture is paced against
    Total: Double;         // media duration, 0 for a live stream
    AV: Double;            // Shown_PTS - Shown_Master of the last frame shown
    Gap: Double;           // clock - last sound fragment, -1 when unknown
    Shown: Int64;
    Dropped_Video: Int64;
    Dropped_Audio: Int64;
    Video_Queue: Integer;
    Audio_Queue: Integer;
    Silent_Frames: Int64;
    Breaks: Int64;         // timeline re-anchors (source jumped or restarted)
    Reconnects: Int64;     // reopens of the container
    Reopen_Fail: Int64;
    Finished: Boolean;
  end;

  T_177_ffmpeg_miniaudio_LiveStreamForm = class(TForm)
    PanelTop: TPanel;
    lblFile: TLabel;
    btnPlay: TButton;
    urlEdit: TEdit;
    chkReconnect: TCheckBox;
    chkRealtime: TCheckBox;
    pbPos: TProgressBar;
    PanelInfo: TPanel;
    lblInfoTitle: TLabel;
    lblBackend: TLabel;
    lblClock: TLabel;
    lblSync: TLabel;
    lblQueue: TLabel;
    lblDrop: TLabel;
    lblSilent: TLabel;
    lblBreaks: TLabel;
    lblReconn: TLabel;
    lblGap: TLabel;
    pb: TDrawEngineLCLControl;
    Memo: TMemo;
    PanelStatus: TPanel;
    lblStatus: TLabel;
    lblRate: TLabel;
    fpsTimer: TTimer;
    procedure FormCreate(Sender: TObject);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
    procedure FormCloseQuery(Sender: TObject; var CanClose: Boolean);
    procedure FormDestroy(Sender: TObject);
    procedure btnPlayClick(Sender: TObject);
    procedure fpsTimerTimer(Sender: TObject);
  private
    FAutoRun_Seconds: Integer;    // -auto:<n>, 0 = off
    FAutoChanged: Boolean;
    FAutoStart_Tick: TTimeTick;
    FOpen_Tick: TTimeTick;
    FUi_Mode: Boolean;            // -ui: drive the controls, write screenshots
    FUi_Step: Integer;
    FUi_Step_Tick: TTimeTick;
    FSource: string;
    FVideo_Width, FVideo_Height: Single;
    FRealtime_Requested: Boolean;
    FReconnect_Requested: Boolean;
    FInfo: TLive_Info;
    FStatus_Queue: TStringList;
    FLast_Status: string;
    { The run log is appended line by line and flushed immediately. A log that is
      only written when the window closes tells nothing about a run that stops
      half way, which is exactly the case a live stream demo is for. }
    FLog: TStringList;
    FLog_Lock: TCritical;
    procedure Log_Line(const Text_: string);
    procedure DoStatus_backcall(Text_: SystemString; const ID: Integer);
    procedure Flush_Status_Queue;
    procedure Refresh_Info;
    procedure Publish_Info(const Value_: TLive_Info);
    procedure Snapshot_Info(out Value_: TLive_Info);
    procedure Ui_Step_Tick;
    function Artifact_Prefix: string;
    procedure Save_Run_Log;
    procedure Save_Window_Png(const FileName: string);
    procedure Load_Source;
    procedure Render_Surface;
    procedure Player_Work;
  public
    raster: TRaster;
    Activted: Boolean;
    destructor Destroy; override;
    { Diagnostic: record every window close request with its exact message, so a
      close that no user asked for cannot be mistaken for a user action. }
    procedure WndProc(var Msg: TLMessage); override;
  end;

var
  _177_ffmpeg_miniaudio_LiveStreamForm: T_177_ffmpeg_miniaudio_LiveStreamForm;

implementation

{$R *.lfm}

const
  { Decoding is resumed once fewer than this many pictures wait; the sound may
    lead the clock by this much before reading pauses. A live stream is fed in
    small steps on purpose: the clock is owned by the card, so a big lead would
    only add latency. }
  C_Video_Queue_High = 30;
  C_Audio_Lead_High = 0.5;
  { A source that stays away longer than this is reported as unreachable and the
    player stops trying, so the demo never spins forever on a dead address. }
  C_Reconnect_Pause_Ms = 400;
  C_Reconnect_Give_Up_Ms = 30000;
  { Not declared in this RTL's Windows unit: needed to copy a layered window. }
  C_CAPTUREBLT = $40000000;

  C_Default_Url = 'udp://127.0.0.1:12345?pkt_size=1316';

function T_177_ffmpeg_miniaudio_LiveStreamForm.Artifact_Prefix: string;
begin
  Result := ExtractFilePath(ParamStr(0)) + ChangeFileExt(ExtractFileName(ParamStr(0)), '');
end;

procedure T_177_ffmpeg_miniaudio_LiveStreamForm.Log_Line(const Text_: string);
begin
  { Called from the worker thread and from the user interface thread: the list
    and the file are guarded, and every line is on disk before the call returns
    so a hang or a hard close cannot swallow the trace. }
  FLog_Lock.Acquire;
  try
      { The status text already carries the thread id, so only the time is added. }
      FLog.Add(FormatDateTime('hh:nn:ss.zzz', Now) + ' | ' + Text_);
      try
          FLog.SaveToFile(Artifact_Prefix + '_run.log');
      except
        { A log that cannot be written must never break playback. }
      end;
  finally
      FLog_Lock.Release;
  end;
end;

procedure T_177_ffmpeg_miniaudio_LiveStreamForm.DoStatus_backcall(Text_: SystemString; const ID: Integer);
begin
  { Called from the worker thread: buffer the line, the timer puts it on screen,
    and put it on disk at once. }
  Log_Line(Text_);
  LockObject(self);
  try
      FStatus_Queue.Add(Text_);
  finally
      UnLockObject(self);
  end;
end;

{ Reads the first non-empty line of <exe name>_url.txt beside the executable.
  Without that file the built-in loopback address is used, which is what the test
  rig pushes to. }
procedure T_177_ffmpeg_miniaudio_LiveStreamForm.Load_Source;
var
  name_: string;
  lines_: TStringList;
  i: Integer;
begin
  FSource := C_Default_Url;
  name_ := ExtractFilePath(ParamStr(0)) +
    ChangeFileExt(ExtractFileName(ParamStr(0)), '') + '_url.txt';
  if not FileExists(name_) then
      exit;
  lines_ := TStringList.Create;
  try
      lines_.LoadFromFile(name_);
      for i := 0 to lines_.Count - 1 do
        if Trim(lines_[i]) <> '' then
          begin
            FSource := Trim(lines_[i]);
            break;
          end;
  finally
      DisposeObject(lines_);
  end;
end;

procedure T_177_ffmpeg_miniaudio_LiveStreamForm.FormCreate(Sender: TObject);
var
  s: string;
begin
  { The log objects come first: the status hook writes into them, and the very
    first DoStatus of the run ("Z.FFMPEG inited") would otherwise hit a nil list. }
  FStatus_Queue := TStringList.Create;
  FLog := TStringList.Create;
  FLog_Lock := TCritical.Create('177log');
  { A new run starts a new file: leftovers from the previous run would mix two
    timelines in one log and make the trace unreadable. }
  FLog.Clear;
  FLog.SaveToFile(Artifact_Prefix + '_run.log');

  AddDoStatusHook(self, DoStatus_backcall);

  if not Z.FFMPEG.FFMPEGOK then
      DoStatus('Z.FFMPEG init failed')
  else
      DoStatus('Z.FFMPEG inited');

  FLast_Status := '';
  FillChar(FInfo, SizeOf(FInfo), 0);
  FRealtime_Requested := False;
  FReconnect_Requested := True;
  FVideo_Width := 0;
  FVideo_Height := 0;

  raster := NewRaster();
  Activted := False;

  Load_Source;
  urlEdit.Text := FSource;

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
  DoStatus('source %s', [FSource]);
end;

destructor T_177_ffmpeg_miniaudio_LiveStreamForm.Destroy;
var
  t0: TTimeTick;
begin
  Activted := False;
  { Waiting for the worker without a bound turns a stuck network or audio call
    into a process that never exits with a blank window on screen. Five seconds
    is far more than a clean stop needs. }
  t0 := GetTimeTick;
  while (TCompute.TotalTask > 0) and (GetTimeTick - t0 < 5000) do
      CheckThread(1);
  if TCompute.TotalTask > 0 then
      Log_Line('worker still busy 5 s after stop, closing the window anyway');

  RemoveDoStatusHook(self);
  Log_Line('--- window closed ---');
  DisposeObject(raster);
  raster := nil;
  DisposeObject(FStatus_Queue);
  FStatus_Queue := nil;
  DisposeObject(FLog);
  FLog := nil;
  DisposeObject(FLog_Lock);
  FLog_Lock := nil;
  inherited Destroy;
end;

procedure T_177_ffmpeg_miniaudio_LiveStreamForm.btnPlayClick(Sender: TObject);
begin
  if Activted then
    begin
      { Second press stops the worker; it clears the surface on its way out. }
      Activted := False;
      exit;
    end;

  if not Z.FFMPEG.FFMPEGOK then
      exit;

  FSource := urlEdit.Text;
  FVideo_Width := pb.ClientWidth;
  FVideo_Height := pb.ClientHeight;
  FillChar(FInfo, SizeOf(FInfo), 0);
  Activted := True;
  { The worker runs on the Z compute pool. RunM_NP takes a plain method of an
    object, which is what replaces the anonymous method of the FMX original. }
  TCompute.RunM_NP(Player_Work);
end;

{ The decode and presentation loop. A live source is fed in small steps: present
  first, read second, so the picture never waits behind a stale queue. }
procedure T_177_ffmpeg_miniaudio_LiveStreamForm.Player_Work;
var
  player: TFFMPEG_Player_Extract_Tool;
  sync: TFFMPEG_Player_Sync_Tool3;
  state: TDecode_State;
  info: TLive_Info;
  eof, presented, gave_up: Boolean;
  shown, reconnects, reopen_fail: Int64;
  dead_tick: TTimeTick;
begin
  DoStatus('Player3 open %s', [FSource]);
  player := TFFMPEG_Player_Extract_Tool.Create(FSource);
  if not player.Ready then
    begin
      DoStatus('cannot open %s', [FSource]);
      DisposeObject(player);
      Activted := False;
      exit;
    end;

  DoStatus('open return: ready=%s, %dx%d', [BoolToStr(player.Ready, True), player.Width, player.Height]);
  sync := TFFMPEG_Player_Sync_Tool3.Create(player, FVideo_Width, FVideo_Height);
  DoStatus('sync tool ready, creating the sound device');
  FillChar(info, SizeOf(info), 0);
  info.Open := True;
  info.Live := player.Live;
  info.Total := player.VideoTotal;
  if info.Total <= 0 then
      info.Total := player.AudioTotal;
  { Prepare opens the MiniAudio device and reports which backend the machine gave
    us (WASAPI here, Null on a machine without a playback device). }
  if sync.AudioTrans.Ready then
      sync.AudioTrans.Prepare;
  DoStatus('sound device prepared');
  info.Sound_Ready := sync.AudioTrans.Sound_Ready;
  info.Backend := sync.AudioTrans.Backend;
  if info.Backend = '' then
      info.Backend := 'none';
  info.Gap := -1;
  Publish_Info(info);
  DoStatus('picture %dx%d, live=%s, sound ready=%s, backend=%s, read timeout=%d ms',
    [player.Width, player.Height, BoolToStr(info.Live, True),
    BoolToStr(info.Sound_Ready, True), info.Backend, player.Read_Timeout_Ms]);

  eof := False;
  gave_up := False;
  shown := 0;
  reconnects := 0;
  reopen_fail := 0;
  dead_tick := 0;
  while Activted do
    begin
      if sync.RealTimeMode <> FRealtime_Requested then
          sync.RealTimeMode := FRealtime_Requested;

      { Present first, read second. A loop that decides on the sound lead would
        almost never present in a live stream - the card is fed right at the
        source edge - and the picture would run at one frame per second behind a
        stale queue. }
      if sync.Raster_Frag_Order.Num > 0 then
        begin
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
        end
      else
        begin
          { No picture queued: a sound only source, or a live source still
            waiting for its keyframe. The sound must keep running. }
          LockObject(raster);
          try
              sync.Update(raster);
          finally
              UnLockObject(raster);
          end;
        end;

      if (not eof) and (sync.Raster_Frag_Order.Num < C_Video_Queue_High) and
        ((not sync.Anchored) or (sync.Audio_Lead_Seconds < C_Audio_Lead_High)) then
        begin
          state := player.ReadAndDecodeFrame;
          case state of
            dsVideo: sync.Process(player.Current_Video);
            dsAudio: sync.Process(player.Current_Audio);
            dsError:
              begin
                eof := True;
                dead_tick := GetTimeTick;
                DoStatus('source lost after %.1f s (read result=%d, video=%s, audio=%s)',
                  [sync.Master_Seconds, player.Last_Read_Result,
                  BoolToStr(sync.Raster_Frag_Order.Num > 0, True),
                  BoolToStr(sync.AudioTrans.Ready, True)]);
              end;
          end;
        end;

      { The sync object raises this when the timeline of this socket can no
        longer be trusted: a restarted source keeps its old tail inside the
        mpegts demuxer, and no packet level filter can separate the two
        timelines. Reopening is the only clean cure, so treat the flag exactly
        like a lost source. Attach_Player clears it again. }
      if (not eof) and sync.Needs_Reopen then
        begin
          eof := True;
          dead_tick := GetTimeTick;
          DoStatus('sync lost the timeline on this socket (breaks=%d, shown=%d): reopening',
            [sync.Timeline_Breaks, shown]);
        end;

      if eof then
        begin
          { A live source is expected to come back: reopen the container and hand
            the new session to the sync object, which is the only way the stream
            records inside it are replaced safely. }
          if FReconnect_Requested and info.Live and
            (GetTimeTick - dead_tick < C_Reconnect_Give_Up_Ms) then
            begin
              TCompute.Sleep(C_Reconnect_Pause_Ms);
              DoStatus('reopening %s (attempt %d)', [FSource, reopen_fail + 1]);
              if player.Reopen then
                begin
                  inc(reconnects);
                  sync.Attach_Player(player, 'reconnected');
                  eof := False;
                  reopen_fail := 0;
                  DoStatus('reconnected #%d: %dx%d, video=%s, audio=%s',
                    [reconnects, player.Width, player.Height,
                    BoolToStr(player.Current_Video <> nil, True),
                    BoolToStr(player.Current_Audio <> nil, True)]);
                end
              else
                begin
                  inc(reopen_fail);
                  DoStatus('reopen failed, source still away');
                end;
            end
          else if (sync.Raster_Frag_Order.Num <= 0) or (not FReconnect_Requested) then
            begin
              if not gave_up then
                begin
                  gave_up := True;
                  DoStatus('playback ended: source away for good (reconnects=%d)', [reconnects]);
                end;
              if sync.Raster_Frag_Order.Num <= 0 then
                  break;
            end;
        end;

      info.Open := True;
      info.Anchored := sync.Anchored;
      { Realtime mode has no clock: the position is the media time of the frame
        on screen. }
      if sync.RealTimeMode then
          info.Master := sync.Shown_PTS
      else
          info.Master := sync.Master_Seconds;
      info.AV := sync.Shown_PTS - sync.Shown_Master;
      info.Gap := sync.Audio_Gap_Seconds;
      info.Shown := shown;
      info.Dropped_Video := sync.Dropped_Video_Frames;
      info.Dropped_Audio := sync.Dropped_Audio_Fragments;
      info.Video_Queue := sync.Raster_Frag_Order.Num;
      info.Audio_Queue := sync.Audio_Frag_Order.Num;
      info.Silent_Frames := sync.AudioTrans.Silent_Frames;
      info.Breaks := sync.Timeline_Breaks;
      info.Reconnects := reconnects;
      info.Reopen_Fail := reopen_fail;
      Publish_Info(info);

      TCompute.Sleep(1);
    end;

  info.Finished := True;
  info.Video_Queue := 0;
  info.Audio_Queue := 0;
  Publish_Info(info);
  DoStatus('play done: shown=%d dropped video=%d audio=%d silent=%d breaks=%d reconnects=%d',
    [info.Shown, info.Dropped_Video, info.Dropped_Audio, info.Silent_Frames,
    info.Breaks, info.Reconnects]);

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

procedure T_177_ffmpeg_miniaudio_LiveStreamForm.Publish_Info(const Value_: TLive_Info);
begin
  LockObject(self);
  try
      FInfo := Value_;
  finally
      UnLockObject(self);
  end;
end;

procedure T_177_ffmpeg_miniaudio_LiveStreamForm.Snapshot_Info(out Value_: TLive_Info);
begin
  LockObject(self);
  try
      Value_ := FInfo;
  finally
      UnLockObject(self);
  end;
end;

{ One frame on screen, done by the Z draw engine only: the engine control owns the
  surface, BeginFrame sizes it to the control, the picture is queued, Render
  executes the queue and repaints the control. No paint box, no canvas drawing. }
procedure T_177_ffmpeg_miniaudio_LiveStreamForm.Render_Surface;
begin
  if raster = nil then
      exit;
  if (pb.ClientWidth < 1) or (pb.ClientHeight < 1) then
      exit;
  pb.BeginFrame;
  { Clear first: the surface keeps its pixels between frames and a picture that
    does not fill the box would leave the previous one in the bars. }
  pb.Engine.FillBox(pb.Engine.ScreenRectV2, DEColor(0, 0, 0, 1));
  LockObject(raster);
  try
      if (raster.Width > 0) and (raster.Height > 0) then
          pb.Engine.FitDrawPicture(raster, raster.BoundsRectV2,
            pb.Engine.ScreenRectV2, 1.0);
  finally
      UnLockObject(raster);
  end;
  pb.Render;
end;

procedure T_177_ffmpeg_miniaudio_LiveStreamForm.Flush_Status_Queue;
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
          { Keep the caret at the end so the newest line is the one in view. }
          Memo.SelStart := Length(Memo.Text);
          Memo.SelLength := 0;
          while Memo.Lines.Count > 2000 do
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

procedure T_177_ffmpeg_miniaudio_LiveStreamForm.Refresh_Info;
var
  info: TLive_Info;
  rate: Double;
begin
  Snapshot_Info(info);

  if not info.Open then
    begin
      lblBackend.Caption := 'backend: waiting';
      lblClock.Caption := 'media clock: -';
      lblSync.Caption := 'a/v error: -';
      lblQueue.Caption := 'queue: -';
      lblDrop.Caption := 'dropped: -';
      lblSilent.Caption := 'silent: -';
      lblBreaks.Caption := 'timeline breaks: 0';
      lblReconn.Caption := 'reconnects: 0';
      lblGap.Caption := 'audio gap: -';
      lblRate.Caption := '';
      pbPos.Position := 0;
      exit;
    end;

  if info.Finished then
    begin
      lblClock.Caption := 'media clock: stopped';
      lblSync.Caption := Format('a/v error: last %.1f ms', [info.AV * 1000]);
      lblQueue.Caption := 'queue: -';
      lblRate.Caption := '';
      pbPos.Position := 0;
      exit;
    end;

  if info.Live then
      lblBackend.Caption := Format('backend: %s / live', [info.Backend])
  else
      lblBackend.Caption := Format('backend: %s / file', [info.Backend]);
  if FRealtime_Requested then
    begin
      lblClock.Caption := Format('media time: %.3f s', [info.Master]);
      lblSync.Caption := 'a/v error: n/a (realtime)';
    end
  else
    begin
      if not info.Anchored then
          lblClock.Caption := 'media clock: waiting for media'
      else if info.Sound_Ready then
          lblClock.Caption := Format('audio clock: %.3f s', [info.Master])
      else
          lblClock.Caption := Format('wall clock: %.3f s', [info.Master]);
      lblSync.Caption := Format('a/v error: %.1f ms', [info.AV * 1000]);
    end;
  lblQueue.Caption := Format('queue: video %d / audio %d', [info.Video_Queue, info.Audio_Queue]);
  lblDrop.Caption := Format('dropped: video %d / audio %d', [info.Dropped_Video, info.Dropped_Audio]);
  lblSilent.Caption := Format('silent frames: %d', [info.Silent_Frames]);
  lblBreaks.Caption := Format('timeline breaks: %d', [info.Breaks]);
  lblReconn.Caption := Format('reconnects: %d (fail %d)', [info.Reconnects, info.Reopen_Fail]);
  { A negative gap is normal - the sound fragment that arrived last is ahead of
    the clock, which is exactly the lead the device plays from. Only the value
    the library uses for "not known yet" is hidden.
    Note: FPC's Format does not know the '+' flag ("%+.3f" prints garbage), so the
    sign is spelled out here instead of asked from the formatter. }
  if info.Gap <= -0.999 then
      lblGap.Caption := 'audio gap: -'
  else if info.Gap >= 0 then
      lblGap.Caption := Format('audio gap: +%.3f s', [info.Gap])
  else
      lblGap.Caption := Format('audio gap: %.3f s', [info.Gap]);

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

procedure T_177_ffmpeg_miniaudio_LiveStreamForm.Ui_Step_Tick;
var
  info: TLive_Info;
  elapsed: TTimeTick;
begin
  elapsed := GetTimeTick - FUi_Step_Tick;
  case FUi_Step of
    0:
      if GetTimeTick - FOpen_Tick > 900 then
        begin
          DoStatus('ui step 1: press play, window %dx%d, client %dx%d',
            [Width, Height, ClientWidth, ClientHeight]);
          btnPlayClick(nil);
          FUi_Step := 1;
          FUi_Step_Tick := GetTimeTick;
        end;
    1:
      if elapsed > 4000 then
        begin
          Snapshot_Info(info);
          Save_Window_Png(Artifact_Prefix + '_ui_1_live.png');
          DoStatus('ui step 2: playing at %.3f s, a/v %.1f ms, gap %.3f s, breaks %d -> screenshot 1',
            [info.Master, info.AV * 1000, info.Gap, info.Breaks]);
          FUi_Step := 2;
          FUi_Step_Tick := GetTimeTick;
        end;
    2:
      { Long enough for the source to be killed and to come back from outside. }
      if elapsed > 9000 then
        begin
          Snapshot_Info(info);
          Save_Window_Png(Artifact_Prefix + '_ui_2_recovered.png');
          DoStatus('ui step 3: after the break at %.3f s, a/v %.1f ms, breaks %d, reconnects %d -> screenshot 2',
            [info.Master, info.AV * 1000, info.Breaks, info.Reconnects]);
          Width := 1360;
          Height := 880;
          FUi_Step := 3;
          FUi_Step_Tick := GetTimeTick;
        end;
    3:
      if elapsed > 1600 then
        begin
          Save_Window_Png(Artifact_Prefix + '_ui_3_resized.png');
          DoStatus('ui step 4: window %dx%d -> screenshot 3, stop and close',
            [Width, Height]);
          btnPlayClick(nil);
          FUi_Step := 4;
          FUi_Step_Tick := GetTimeTick;
        end;
    4:
      if elapsed > 600 then
        begin
          FUi_Step := 5;
          Close;
        end;
  end;
end;

procedure T_177_ffmpeg_miniaudio_LiveStreamForm.fpsTimerTimer(Sender: TObject);
begin
  Render_Surface;
  Flush_Status_Queue;
  Refresh_Info;

  { The check boxes are read here, on the main thread, and handed to the worker
    as plain flags. }
  FRealtime_Requested := chkRealtime.Checked;
  FReconnect_Requested := chkReconnect.Checked;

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
      DoStatus('auto run: starting playback of %s', [FSource]);
      btnPlayClick(nil);
    end
  else if FAutoChanged and (GetTimeTick - FAutoStart_Tick > Int64(FAutoRun_Seconds) * 1000) then
      Close;
end;

procedure T_177_ffmpeg_miniaudio_LiveStreamForm.Save_Run_Log;
begin
  { The log is already on disk line by line; this only marks the end of the run
    so a truncated file is recognisable as a hung run rather than a finished one. }
  Log_Line('--- run log saved ---');
end;

{ Copies the window into a PNG from the screen. A control paint would miss the
  picture: the video lives in the surface bitmap under the paint box, and
  PrintWindow on a composited window comes back without it. }
procedure T_177_ffmpeg_miniaudio_LiveStreamForm.Save_Window_Png(const FileName: string);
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
begin
  Wnd := Handle;
  if Wnd = 0 then
      exit;
  SetForegroundWindow(Wnd);
  GetWindowRect(Wnd, R);
  W := R.Right - R.Left;
  H := R.Bottom - R.Top;
  if (W <= 0) or (H <= 0) then
      exit;
  { A window that hangs over the edge of the desktop cannot be copied from the
    screen: BitBlt would leave the off-screen part black. Report the geometry so
    a clipped shot can never pass for a real one. }
  Log_Line(Format('screen shot: window %dx%d at %d,%d, client %dx%d, file %s',
    [W, H, R.Left, R.Top, ClientWidth, ClientHeight, ExtractFileName(FileName)]));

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
      { Another topmost window (a tool window, a splash, anything) would be
        copied over the picture and the shot would show its pixels instead of
        ours. Raise this window for the copy and hand the z-order back after. }
      SetWindowPos(Wnd, HWND_TOPMOST, 0, 0, 0, 0,
        SWP_NOMOVE or SWP_NOSIZE or SWP_NOACTIVATE);
      TCompute.Sleep(150);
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
                            (verified: RColor(255,0,0) stores 00 00 FF FF), so the
                            four bytes are copied as they are. Only the alpha byte
                            is forced: a DIB copy often carries zero. }
                          dstRow^ := srcRow^ or $FF000000;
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
      SetWindowPos(Wnd, HWND_NOTOPMOST, 0, 0, 0, 0,
        SWP_NOMOVE or SWP_NOSIZE or SWP_NOACTIVATE);
      SelectObject(MemDC, Old);
      DeleteObject(Bmp);
      DeleteDC(MemDC);
      ReleaseDC(0, DC);
  end;
end;

procedure T_177_ffmpeg_miniaudio_LiveStreamForm.FormCloseQuery(Sender: TObject;
  var CanClose: Boolean);
begin
  { A close request that nobody in this demo asked for would cut the unattended
    self test short: every screenshot after that step would be missing and the
    run log would end half way, which reads exactly like a crash. Record who
    asked, and while the -ui run is still stepping, refuse it. A normal run and
    the final step are unaffected. }
  Log_Line(Format('close query: step %d, -ui=%s, can close=%s',
    [FUi_Step, BoolToStr(FUi_Mode, True), BoolToStr(CanClose, True)]));
  if FUi_Mode and (FUi_Step < 5) then
    begin
      CanClose := False;
      Log_Line('close refused: the -ui self test has not reached its last step');
    end;
end;

procedure T_177_ffmpeg_miniaudio_LiveStreamForm.WndProc(var Msg: TLMessage);
begin
  { Diagnostic for an unattended run: name the exact message when a window close
    is requested, because "the window closed by itself" must never stay a guess.
    WM_SYSCOMMAND with SC_CLOSE is what the title bar button and Alt+F4 produce,
    a bare WM_CLOSE usually comes from another process. }
  if (Msg.Msg = WM_CLOSE) or (Msg.Msg = WM_QUERYENDSESSION) or
    (Msg.Msg = WM_ENDSESSION) or
    ((Msg.Msg = WM_SYSCOMMAND) and ((Msg.WParam and $FFF0) = SC_CLOSE)) then
    begin
      Log_Line(Format('window message %d ($%.8x) wparam=%d lparam=%d at step %d',
        [Msg.Msg, Msg.Msg, Msg.WParam, Msg.LParam, FUi_Step]));
    end;
  inherited WndProc(Msg);
end;

procedure T_177_ffmpeg_miniaudio_LiveStreamForm.FormClose(Sender: TObject;
  var Action: TCloseAction);
var
  t0: TTimeTick;
begin
  { The picture exists in the window only while playback runs, so the screenshot
    goes first, then the worker is stopped and the log is written with all of its
    closing lines. }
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

{ No form-level OnDestroy handler in the .lfm: Destroy above releases the Z
  objects in a defined order. }
procedure T_177_ffmpeg_miniaudio_LiveStreamForm.FormDestroy(Sender: TObject);
begin
end;

initialization
  { Z.DrawEngine.LCL.Control registers its components for the editor but not for
    the class registry, and the .lfm names the class directly, so stream it here.
    Qualified: FPC's Windows unit also has a RegisterClass(TSomeWindowClass). }
  Classes.RegisterClass(TDrawEngineLCLControl);
end.
