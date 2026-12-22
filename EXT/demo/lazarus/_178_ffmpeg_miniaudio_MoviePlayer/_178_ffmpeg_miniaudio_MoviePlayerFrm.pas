unit _178_ffmpeg_miniaudio_MoviePlayerFrm;

{ Local film and camera clip player on Z.FFMPEG.Player3, ported from the
  FireMonkey suite to Lazarus/LCL.

  The point of this demo is a long run: open a whole film, watch it to the end,
  and the picture must still be in step with the sound after two hours. The
  player therefore shows the frame level accounting of the library on screen,
  not just the picture:

    a/v error        where the picture is against where the sound has reached
    frame queue lag  sound fragments against pictures, both by media PTS
    drift fixes      periodic inspections that had to correct something

  Porting notes (what differs from the FMX original and why):

    * FMX draws through TDrawEngineInterface_FMX and DrawPool. LCL has no such
      canvas, and this port draws no video behind a paint box: the picture is
      presented by the Z render engine control TDrawEngineLCLControl from
      Z.DrawEngine.LCL.Control. It owns the surface, we queue the picture and ask
      it to render, so every pixel on screen comes from the Z draw engine.
    * FMX layouts and an embedded TEditButton do not exist in LCL; the toolbar is
      a TPanel with explicitly placed, anchored children, which is the order the
      FMX demo shows on screen.
    * TCompute.RunP_NP with an anonymous method is not available: FPC 3.2.2 has
      no anonymous methods. The worker is a method of the form handed to
      TCompute.RunM_NP, so it still runs on the Z compute pool. The log writer
      became a method too.
    * The FMX shutdown watchdog (TerminateProcess after eight seconds) is gone.
      LCL ends the message loop when the main form is freed, which was measured
      here; the watchdog only existed for an FMX close that hung.
    * File names use FPC's SysUtils instead of System.IOUtils, and Windows
      MultiByteToWideChar is used where the FMX build relied on TEncoding, so a
      media list saved in the system code page still decodes to a path that
      exists.
    * Screenshots are written on the calling thread. The FMX build handed the
      file to a thread and waited 800 ms because its exe could sit on a sleeping
      network share; this demo is started from a local folder, and a synchronous
      write keeps the code honest about what it waits for.

  Media rules of the demo suite: the film to open is read from
  <exe name>_media.txt beside the executable (first non-empty line, relative to
  the executable's folder), the run log and the screenshots are written beside
  the executable. Nothing is opened by an absolute path.

  Command line: "-auto:<seconds>" plays the file from _media.txt for that long
  and closes itself; "-ui" drives the real controls and writes one screenshot
  per step; "-device" forces the sound clock on a machine without a card. }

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
  { Everything the worker publishes to the form. Written under the form's lock
    and read by the timer, so no UI object is ever touched off the main thread. }
  TPlay_Info = record
    Backend: string;
    Sound_Ready: Boolean;
    Null_Clock: Boolean;
    Audio_Measured: Boolean;
    Open: Boolean;
    Anchored: Boolean;
    Master: Double;        // media time
    Total: Double;         // media duration in seconds
    Shown_PTS: Double;     // media time of the picture on screen
    Audio_PTS: Double;     // media time the sound has reached
    AV: Double;            // Shown_PTS - Audio_PTS
    Data_Lag: Double;      // Audio_Input_PTS - Video_Input_PTS, -1 when n/a
    Fps: Double;           // pictures shown per second, measured
    Source_Fps: Double;
    Gap: Double;           // clock - last sound fragment, -1 when unknown
    Shown: Int64;
    Dropped_Video: Int64;
    Dropped_Audio: Int64;
    Video_Queue: Integer;
    Audio_Queue: Integer;
    Silent_Frames: Int64;
    Breaks: Int64;
    Drift_Fix: Int64;
    Drift_Worst: Double;
    Finished: Boolean;
  end;

  T_178_ffmpeg_miniaudio_MoviePlayerForm = class(TForm)
    PanelTop: TPanel;
    lblFile: TLabel;
    btnOpen: TButton;
    btnPlay: TButton;
    btnStop: TButton;
    pbPos: TProgressBar;
    pathEdit: TEdit;
    PanelInfo: TPanel;
    lblInfoTitle: TLabel;
    lblBackend: TLabel;
    lblClock: TLabel;
    lblSync: TLabel;
    lblDataLag: TLabel;
    lblFps: TLabel;
    lblQueue: TLabel;
    lblDrop: TLabel;
    lblSilent: TLabel;
    lblDrift: TLabel;
    lblBreaks: TLabel;
    lblGap: TLabel;
    pb: TDrawEngineLCLControl;
    PanelStatus: TPanel;
    lblStatus: TLabel;
    lblRate: TLabel;
    Memo: TMemo;
    fpsTimer: TTimer;
    OpenDlg: TOpenDialog;
    procedure FormCreate(Sender: TObject);
    procedure DoFormClose(Sender: TObject; var Action: TCloseAction);
    procedure btnOpenClick(Sender: TObject);
    procedure btnPlayClick(Sender: TObject);
    procedure btnStopClick(Sender: TObject);
    procedure fpsTimerTimer(Sender: TObject);
    procedure pbPosMouseDown(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer);
    procedure pbPosMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
    procedure pbPosMouseUp(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer);
  private
    FAutoRun_Seconds: Integer;
    FAutoRun_Tick: TTimeTick;
    FAuto_Started: Boolean;
    FAuto_Play_Tick: TTimeTick;
    { Unattended-run guards: whether a source could be resolved, checked at a
      quiet rate, and when it was last checked. }
    FAuto_Source_Ok: Boolean;
    FAuto_Check_Tick: TTimeTick;
    FUi_Mode: Boolean;
    FUi_Step: Integer;
    FUi_Step_Tick: TTimeTick;
    FSource: string;
    FVideo_Width, FVideo_Height: Single;
    FUser_Paused: Boolean;
    { Drag state of the progress bar. The bar is a plain TProgressBar: the press
      and the release are turned into a fraction here, the bar only shows the
      preview, and the worker performs the actual seek. Nothing touches the
      decoder from the user interface thread. }
    FSeek_Drag: Boolean;
    FSeek_Total: Double;
    FSeek_Rate: Single;
    FSeek_Target: Double;
    FSeek_Request: Integer;
    { When the bar was last released. The decoder needs a moment to walk from
      the key frame to the requested place; during that walk the picture is
      legitimately behind and must not be called "decode cannot keep up". }
    FLast_Seek_Tick: TTimeTick;
    FWorker_Active: Boolean;
    { Set by the worker itself as its very last act, after the player and the
      sync tool are released. TCompute.TotalTask only falls back to zero when
      the pool reaps the task, which was measured at about a second - that
      second was paid on every single close. }
    FWorker_Done: Boolean;
    { True from the moment a worker was started. Closing waits for FWorker_Done
      only when a worker exists: with no film chosen none was ever started, and
      the old unconditional wait cost two seconds of dead time on every such
      close. }
    FWorker_Started: Boolean;
    { -device: pretend the machine has a sound card, so the media clock runs on
      frames the device played. Test only. }
    FForce_Device_Clock: Boolean;
    FInfo: TPlay_Info;
    FStatus_Queue: TStringList;
    { Lines go into a queue and the writer thread drains it, so the playback path
      never waits for the disk. A slow or unreachable folder then costs the
      writer only: it holds its batch and tries again. }
    FLog_Queue: TStringList;
    FLog_Queue_Lock: TCritical;
    FLog_Writer_Stop: Integer;
    FLog_Writer_Done: Boolean;
    FLog_Dropped: Int64;
    FFps_Tick: TTimeTick;
    FFps_Count: Int64;
    FFps_Value: Double;
    { Shown counter of the last rendered picture: the engine control is asked to
      draw only when the worker published a new frame or the surface was
      resized, which is what a paint box's invalidation used to do. }
    FLast_Rendered_Shown: Int64;
    FRender_Needed: Boolean;
    procedure Log_Line(const Text_: string);
    procedure Log_Writer_Work;
    procedure Log_Flush;
    procedure DoStatus_backcall(Text_: SystemString; const ID: Integer);
    procedure Flush_Status_Queue;
    procedure Refresh_Info;
    procedure Publish_Info(const Value_: TPlay_Info);
    procedure Seek_Preview(const X: Integer);
    procedure Send_Bar_Messages(const Frac_From, Frac_To: Double);
    procedure Ui_Step_Tick;
    function Artifact_Prefix: string;
    function Run_Log_File: string;
    procedure Save_Run_Log;
    procedure Save_Window_Png(const FileName: string);
    procedure Render_Surface;
    procedure Load_Source;
    procedure Save_Source;
    function Resolve_Source(const Raw: string): string;
    procedure Start_Playback;
    procedure Stop_Playback;
    procedure Player_Work;
  public
    raster: TRaster;
    destructor Destroy; override;
  end;

var
  _178_ffmpeg_miniaudio_MoviePlayerForm: T_178_ffmpeg_miniaudio_MoviePlayerForm;

implementation

{ The designer form lives in the .lfm beside this unit; without this directive the
  resource is never linked and LCL creates an empty window instead. }
{$R *.lfm}

const
  { Reading is paused above this many queued pictures. A file is read ahead by
    a comfortable margin: memory is cheap and it keeps the decoder away from the
    presentation deadline. }
  C_Video_Queue_High = 24;
  { The picture queue may never grow past this. Pictures that arrive while the
    reader is catching up on sound only are decoded and thrown away rather than
    stacked. }
  C_Video_Queue_Hard = 48;
  { Below this much sound ahead of the clock the reader keeps going even with a
    full picture queue. Gating the reader on the picture queue alone was the
    deadlock: the card ran dry, the media clock counts sound really played and
    therefore stood still, the picture queue was never consumed again and the
    film froze half way. }
  C_Audio_Lead_Low = 0.20;
  C_Audio_Lead_High = 1.0;
  { Frames that may be read in one round, so the per second diagnostics and the
    pause flag are still looked at when the decoder is far ahead. }
  C_Read_Per_Round = 16;
  { Not declared in this RTL's Windows unit: needed to copy a layered window. }
  C_CAPTUREBLT = $40000000;

{ ---------------------------------------------------------------------- }
{ Small file helpers                                                      }
{ ---------------------------------------------------------------------- }

{ True when every byte sequence in Data is well formed UTF-8.

  The media file is a one line text file any editor may have written. A file
  saved as UTF-8 and a file saved in the system code page look identical in a
  text viewer but decode to different strings, and a path decoded the wrong way
  contains characters the user never typed, so the exists test fails on a file
  that is plainly there. The bytes decide which decoder is right. }
function Bytes_Are_Utf8(const Data: TBytes): Boolean;
var
  i, n, need, k: Integer;
  c: Byte;
begin
  Result := False;
  n := Length(Data);
  i := 0;
  { A byte order mark is not part of the text. }
  if (n >= 3) and (Data[0] = $EF) and (Data[1] = $BB) and (Data[2] = $BF) then
      i := 3;
  while i < n do
    begin
      c := Data[i];
      if c < $80 then
        begin
          inc(i);
          continue;
        end;
      if (c and $E0) = $C0 then
          need := 1
      else if (c and $F0) = $E0 then
          need := 2
      else if (c and $F8) = $F0 then
          need := 3
      else
          exit;
      if i + need >= n then
          exit;
      for k := 1 to need do
        if (Data[i + k] and $C0) <> $80 then
            exit;
      inc(i, need + 1);
    end;
  Result := True;
end;

{ Turns the bytes of a small text file into a string, whatever wrote it: UTF-8
  with or without a byte order mark, or the system code page. The result is the
  encoding this program runs in (LCL sets UTF-8), so a path read here is the
  path a user typed. }
function Text_From_Bytes(const Data: TBytes): string;
var
  off, n, need: Integer;
  w: WideString;
begin
  Result := '';
  off := 0;
  n := Length(Data);
  if (n >= 3) and (Data[0] = $EF) and (Data[1] = $BB) and (Data[2] = $BF) then
      off := 3;
  if n <= off then
      exit;
  if Bytes_Are_Utf8(Data) then
    begin
      SetLength(Result, n - off);
      if n - off > 0 then
          Move(Data[off], Result[1], n - off);
      exit;
    end;
  { Not UTF-8: it was written in the system code page, so decode with it. }
  need := MultiByteToWideChar(CP_ACP, 0, @Data[off], n - off, nil, 0);
  if need <= 0 then
      exit;
  SetLength(w, need);
  MultiByteToWideChar(CP_ACP, 0, @Data[off], n - off, PWideChar(w), need);
  Result := UTF8Encode(w);
end;

{ Appends Text_ to a file as UTF-8, creating the file when it is not there.
  Used for the run log, which is written line by line while the program works. }
procedure Append_Utf8(const FileName, Text_: string);
var
  fs: TFileStream;
  b: UTF8String;
begin
  if Text_ = '' then
      exit;
  b := UTF8Encode(Text_);
  if FileExists(FileName) then
      fs := TFileStream.Create(FileName, fmOpenWrite or fmShareDenyNone)
  else
      fs := TFileStream.Create(FileName, fmCreate or fmShareDenyNone);
  try
      fs.Seek(0, soEnd);
      if Length(b) > 0 then
          fs.WriteBuffer(b[1], Length(b));
  finally
      fs.Free;
  end;
end;

{ Writes a whole file as UTF-8, replacing whatever was there. }
procedure Write_Utf8(const FileName, Text_: string);
var
  fs: TFileStream;
  b: UTF8String;
begin
  fs := TFileStream.Create(FileName, fmCreate or fmShareDenyNone);
  try
      b := UTF8Encode(Text_);
      if Length(b) > 0 then
          fs.WriteBuffer(b[1], Length(b));
  finally
      fs.Free;
  end;
end;

{ ---------------------------------------------------------------------- }
{ Logging                                                                 }
{ ---------------------------------------------------------------------- }
procedure T_178_ffmpeg_miniaudio_MoviePlayerForm.Log_Line(const Text_: string);
var
  line_: string;
begin
  { Called from the worker thread and from the user interface thread. The only
    work done here is appending to memory: the disk write belongs to the writer
    thread. }
  line_ := FormatDateTime('hh:nn:ss.zzz', Now) + ' | ' + Text_;
  if FLog_Queue_Lock <> nil then
    begin
      FLog_Queue_Lock.Acquire;
      try
          FLog_Queue.Add(line_);
          { A folder that stays away for minutes must not cost memory without
            limit: the oldest lines go, and the count of what was lost is kept. }
          while FLog_Queue.Count > 50000 do
            begin
              FLog_Queue.Delete(0);
              inc(FLog_Dropped);
            end;
      finally
          FLog_Queue_Lock.Release;
      end;
    end;
end;

{ Drains the queue into the run log, in batches, on its own compute task. A
  failed or slow write costs this task only: it waits and tries again with the
  batch it already holds, so nothing is lost while the disk is busy. }
procedure T_178_ffmpeg_miniaudio_MoviePlayerForm.Log_Writer_Work;
var
  batch: TStringList;
  text_: string;
  fn: string;
begin
  fn := Run_Log_File;
  batch := TStringList.Create;
  try
      { The stop test sits after the drain, not before the sleep: the closing
        lines are queued by the time the window goes away, and a writer that
        breaks out first would lose the whole close trace. }
      while True do
        begin
          TCompute.Sleep(200);
          FLog_Queue_Lock.Acquire;
          try
              if FLog_Queue.Count > 0 then
                begin
                  batch.Assign(FLog_Queue);
                  FLog_Queue.Clear;
                end;
          finally
              FLog_Queue_Lock.Release;
          end;
          if batch.Count > 0 then
            begin
              text_ := batch.Text;
              batch.Clear;
              try
                  Append_Utf8(fn, text_);
              except
                { The folder is busy. Hold the lines and try again shortly,
                  without spinning. }
                TCompute.Sleep(500);
                batch.Text := text_;
              end;
            end;
          if FLog_Writer_Stop <> 0 then
              break;
        end;
  finally
      batch.Free;
      FLog_Writer_Done := True;
  end;
end;

{ Writes what is still queued, on the calling thread, after asking the writer to
  finish. The process leaves a few milliseconds after the window closes, so the
  close and destroy lines would otherwise be queued and never reach the file.
  Bounded: the writer is given 700 ms. }
procedure T_178_ffmpeg_miniaudio_MoviePlayerForm.Log_Flush;
var
  text_: string;
  t0: TTimeTick;
begin
  FLog_Writer_Stop := 1;
  t0 := GetTimeTick;
  while (not FLog_Writer_Done) and
    (Int64(GetTimeTick) - Int64(t0) < 700) do
      TCompute.Sleep(10);
  text_ := '';
  if FLog_Queue <> nil then
    begin
      FLog_Queue_Lock.Acquire;
      try
          if FLog_Queue.Count > 0 then
            begin
              text_ := FLog_Queue.Text;
              FLog_Queue.Clear;
            end;
      finally
          FLog_Queue_Lock.Release;
      end;
    end;
  if text_ <> '' then
    try
        Append_Utf8(Run_Log_File, text_);
    except
      { The close path must not be held by a write that cannot land. }
    end;
end;

procedure T_178_ffmpeg_miniaudio_MoviePlayerForm.DoStatus_backcall(
  Text_: SystemString; const ID: Integer);
begin
  { Called from the worker thread: buffer the line, the timer puts it on screen,
    and put it on disk at once through the queue. }
  Log_Line(Text_);
  LockObject(self);
  try
      FStatus_Queue.Add(Text_);
  finally
      UnLockObject(self);
  end;
end;

{ Everything this demo reads or writes lives beside the executable and carries
  its name, so the exe and its files can be copied anywhere together. The name is
  expanded once: a program started through a relative name must still write next
  to its own exe and not into whatever folder it was started from. }
function T_178_ffmpeg_miniaudio_MoviePlayerForm.Artifact_Prefix: string;
begin
  Result := ChangeFileExt(ExpandFileName(ParamStr(0)), '');
end;

function T_178_ffmpeg_miniaudio_MoviePlayerForm.Run_Log_File: string;
begin
  Result := Artifact_Prefix + '_run.log';
end;

procedure T_178_ffmpeg_miniaudio_MoviePlayerForm.Save_Run_Log;
begin
  { The log is already on disk line by line; this only closes the run. }
  Log_Line('--- run log saved ---');
end;

{ Reads the first non-empty line of <exe name>_media.txt beside the executable.
  Without that file the box stays empty and the user picks a film by hand. }
procedure T_178_ffmpeg_miniaudio_MoviePlayerForm.Load_Source;
var
  n, body: string;
  raw: TBytes;
  lst: TStringList;
  i: Integer;
  fs: TFileStream;
begin
  FSource := '';
  n := Artifact_Prefix + '_media.txt';
  if not FileExists(n) then
      exit;
  fs := TFileStream.Create(n, fmOpenRead or fmShareDenyNone);
  try
      SetLength(raw, fs.Size);
      if fs.Size > 0 then
          fs.ReadBuffer(raw[0], fs.Size);
  finally
      fs.Free;
  end;
  body := Text_From_Bytes(raw);
  lst := TStringList.Create;
  try
      lst.Text := body;
      for i := 0 to lst.Count - 1 do
        if Trim(lst[i]) <> '' then
          begin
            FSource := Trim(lst[i]);
            break;
          end;
  finally
      lst.Free;
  end;
end;

{ Remembers the chosen film beside the executable as <exe name>_media.txt, so
  the next start opens the same one without a dialog. The path is stored as the
  user typed it; a relative name stays relative, which is what keeps the exe and
  its files portable together. }
procedure T_178_ffmpeg_miniaudio_MoviePlayerForm.Save_Source;
begin
  if Trim(pathEdit.Text) = '' then
      exit;
  try
      Write_Utf8(Artifact_Prefix + '_media.txt', Trim(pathEdit.Text) + #13#10);
  except
    { A read only folder must not break the player. }
  end;
end;

{ ---------------------------------------------------------------------- }
{ Playback worker                                                         }
{ ---------------------------------------------------------------------- }
{ Turns what the edit box holds into a path that exists, and says why when it
  does not. A bare name is resolved against the folder of the executable, never
  against the working directory: the exe and its files can be copied anywhere
  and still find each other. An empty result means nothing was started. }
function T_178_ffmpeg_miniaudio_MoviePlayerForm.Resolve_Source(const Raw: string): string;
var
  url: string;
begin
  Result := '';
  url := Trim(Raw);
  if url = '' then
    begin
      DoStatus('no file chosen: press "open..." first or type a path');
      exit;
    end;
  if (ExtractFileDrive(url) = '') and (Pos('://', url) = 0) and
    (Copy(url, 1, 1) <> '\') and (Copy(url, 1, 1) <> '/') then
      url := ExtractFilePath(ParamStr(0)) + url;
  if not FileExists(url) then
    begin
      DoStatus('file not found: %s', [url]);
      exit;
    end;
  Result := url;
end;

procedure T_178_ffmpeg_miniaudio_MoviePlayerForm.Start_Playback;
var
  url: string;
begin
  if FWorker_Active then
      exit;
  url := Resolve_Source(Trim(pathEdit.Text));
  if url = '' then
      exit;

  FSource := url;
  FVideo_Width := pb.ClientWidth;
  FVideo_Height := pb.ClientHeight;
  FUser_Paused := False;
  FSeek_Drag := False;
  FSeek_Request := 0;
  FSeek_Target := 0;
  FWorker_Active := True;
  FWorker_Done := False;
  FWorker_Started := True;
  FillChar(FInfo, SizeOf(FInfo), 0);
  FInfo.Finished := False;
  FLast_Rendered_Shown := -1;
  FFps_Tick := GetTimeTick;
  FFps_Count := 0;
  FFps_Value := 0;

  Log_Line(Format('how to use: "open..." picks a film, "play" starts it and ' +
    'pauses it again, "stop" ends it. playing %s', [url]));

  { The worker runs on the Z compute pool. RunM_NP takes a plain method of an
    object, which is what replaces the anonymous method of the FMX original. }
  TCompute.RunM_NP(Player_Work);
end;

{ The decoding and presentation loop. One iteration is one scheduling decision:
  present a due frame, read ahead while the queues ask for it, publish the
  accounting. Nothing here touches the user interface. }
procedure T_178_ffmpeg_miniaudio_MoviePlayerForm.Player_Work;
var
  player: TFFMPEG_Player_Extract_Tool;
  sync: TFFMPEG_Player_Sync_Tool3;
  state: TDecode_State;
  info: TPlay_Info;
  eof, gave_up, has_audio: Boolean;
  reads: Integer;
  dropped_by_reader: Int64;
  shown: Int64;
  tick0, line_tick, fps_tick: TTimeTick;
  fps_shown: Int64;
  last_master: Double;
  paused_done: Boolean;
  resume_tick: TTimeTick;
begin
  paused_done := False;
  resume_tick := 0;
  DoStatus('open %s', [FSource]);
  player := TFFMPEG_Player_Extract_Tool.Create(FSource);
  if not player.Ready then
    begin
      DoStatus('cannot open %s', [FSource]);
      DisposeObject(player);
      FWorker_Active := False;
      FWorker_Done := True;
      exit;
    end;
  DoStatus('open return: ready=%s, %dx%d, %.1f s, fps %.2f, audio=%s',
    [BoolToStr(player.Ready, True), player.Width, player.Height,
    player.VideoTotal, player.VideoPSF, BoolToStr(player.Current_Audio <> nil, True)]);
  { A source without a sound track has nothing to feed, so the reader stays
    gated on the picture queue alone; see the read loop. }
  has_audio := player.Current_Audio <> nil;
  dropped_by_reader := 0;

  sync := TFFMPEG_Player_Sync_Tool3.Create(player, FVideo_Width, FVideo_Height);
  { -device: the sound card path on a machine without a card. The device still
    reports Null, but the clock is taken from played frames, which is exactly
    the code the real card would run. }
  if FForce_Device_Clock then
    begin
      sync.Force_Device_Clock := True;
      DoStatus('test mode: device clock forced (no card needed)');
    end;
  if sync.AudioTrans.Ready then
      sync.AudioTrans.Prepare;
  DoStatus('sound: ready=%s backend=%s null_clock=%s',
    [BoolToStr(sync.AudioTrans.Sound_Ready, True), sync.AudioTrans.Backend,
    BoolToStr(sync.AudioTrans.Null_Clock, True)]);

  FillChar(info, SizeOf(info), 0);
  info.Open := True;
  info.Total := player.VideoTotal;
  if info.Total <= 0 then
      info.Total := player.AudioTotal;
  info.Source_Fps := player.VideoPSF;
  info.Sound_Ready := sync.AudioTrans.Sound_Ready;
  info.Null_Clock := sync.AudioTrans.Null_Clock;
  info.Backend := sync.AudioTrans.Backend;
  if info.Backend = '' then
      info.Backend := 'none';
  info.Gap := -1;
  info.Data_Lag := -1;
  Publish_Info(info);

  eof := False;
  gave_up := False;
  shown := 0;
  tick0 := GetTimeTick;
  line_tick := tick0;
  fps_tick := tick0;
  fps_shown := 0;
  last_master := 0;

  while FWorker_Active do
    begin
      { A seek asked for by the user runs here, on the thread that owns the
        demuxer and the decoders. The hand over is one way: the form writes the
        target and then the flag with InterlockedExchange, so this side never
        picks up a half written time. }
      if InterlockedExchange(FSeek_Request, 0) = 1 then
        begin
          DoStatus('seek requested by the user: %.2f s', [FSeek_Target]);
          if sync.Seek_To(FSeek_Target) then
            begin
              { The jump may land after the end of the file was reported. }
              eof := False;
              gave_up := False;
              info.Finished := False;
              { The clock moved, so the per second line and the frame rate
                window start again from the new position. }
              line_tick := GetTimeTick;
              fps_tick := GetTimeTick;
              fps_shown := shown;
            end
          else
              DoStatus('seek to %.2f s was refused', [FSeek_Target]);
        end;

      { Pause: the clock is frozen and nothing is read, so the frame that was on
        screen stays there and the sound picks up exactly where it stopped
        instead of skipping the whole pause.

        The device is suspended once, on entering the pause, not on every round:
        a Stop/Start pair on the sound device every 20 ms left the card stopped
        but reported as playing, and the film never continued after the resume
        (measured: clock frozen at the pause point, fps 0). }
      if FUser_Paused then
        begin
          if not paused_done then
            begin
              sync.Pause;
              paused_done := True;
            end;
          TCompute.Sleep(20);
          Continue;
        end;
      paused_done := False;
      if sync.Paused then
        begin
          sync.Resume;
          resume_tick := GetTimeTick;
          DoStatus('resumed at %.3f s', [sync.Master_Seconds]);
        end;

      if sync.Raster_Frag_Order.Num > 0 then
        begin
          if sync.Update(raster) then
            begin
              inc(shown);
              raster.Update;
            end;
        end
      else
          sync.Update(raster);

      { Read ahead. Two conditions may keep the reader going, and the sound one
        wins: a full picture queue stops the reader only while there is still
        sound in hand. Gating on the picture queue alone deadlocked the player -
        the card ran dry, the clock (which counts sound really played, not
        silence) stood still, so no picture was consumed any more, so the queue
        stayed full and the reader stayed stopped. Pictures that arrive while the
        queue is already at the hard limit are decoded and dropped: wasting one
        decode beats starving the sound, and the drop is counted. }
      if not eof then
        begin
          reads := 0;
          while (not eof) and (reads < C_Read_Per_Round) and
            ((sync.Raster_Frag_Order.Num < C_Video_Queue_High) or
            (has_audio and sync.Anchored and
            (sync.Audio_Lead_Seconds < C_Audio_Lead_Low))) do
            begin
              inc(reads);
              state := player.ReadAndDecodeFrame;
              case state of
                dsVideo:
                  if sync.Raster_Frag_Order.Num >= C_Video_Queue_Hard then
                    begin
                      inc(dropped_by_reader);
                      if (dropped_by_reader mod 120) = 1 then
                          DoStatus('picture queue at the hard limit (%d), ' +
                            'dropping pictures to keep the sound fed: %d dropped',
                            [C_Video_Queue_Hard, dropped_by_reader]);
                    end
                  else
                      sync.Process(player.Current_Video);
                dsAudio:
                  sync.Process(player.Current_Audio);
                dsError:
                  begin
                    eof := True;
                    DoStatus('end of file at %.3f s (read result=%d, shown=%d)',
                      [sync.Master_Seconds, player.Last_Read_Result, shown]);
                  end;
              end;
            end;
        end;

      info.Open := True;
      info.Anchored := sync.Anchored;
      info.Master := sync.Master_Seconds;
      info.Shown_PTS := sync.Shown_PTS;
      info.Audio_PTS := sync.Audio_Play_PTS;
      info.Audio_Measured := sync.Audio_Measured;
      info.AV := sync.Shown_PTS - sync.Audio_Play_PTS;
      info.Data_Lag := sync.Data_Lag_Seconds;
      info.Gap := sync.Audio_Gap_Seconds;
      info.Shown := shown;
      info.Dropped_Video := sync.Dropped_Video_Frames;
      info.Dropped_Audio := sync.Dropped_Audio_Fragments;
      info.Video_Queue := sync.Raster_Frag_Order.Num;
      info.Audio_Queue := sync.Audio_Frag_Order.Num;
      info.Silent_Frames := sync.AudioTrans.Silent_Frames;
      info.Breaks := sync.Timeline_Breaks;
      info.Drift_Fix := sync.Drift_Fix_Num;
      info.Drift_Worst := sync.Drift_Worst;
      { Measured presentation rate: pictures really shown per second. }
      if GetTimeTick - fps_tick >= 1000 then
        begin
          info.Fps := (shown - fps_shown) * 1000 / (GetTimeTick - fps_tick);
          fps_tick := GetTimeTick;
          fps_shown := shown;
        end;
      Publish_Info(info);
      last_master := info.Master;

      if eof and (sync.Raster_Frag_Order.Num <= 0) then
        begin
          if not gave_up then
            begin
              gave_up := True;
              info.Finished := True;
              Publish_Info(info);
              DoStatus('playback ended at %.3f s: shown=%d dropped=%d/%d silent=%d',
                [last_master, shown, info.Dropped_Video, info.Dropped_Audio,
                info.Silent_Frames]);
            end;
          { A file has no more to give. Freeze the clock and let the device go
            quiet: left running, the clock would walk past the end while the
            picture stands still. }
          sync.Pause;
          DoStatus('last frame kept on screen, clock frozen at %.3f s',
            [sync.Master_Seconds]);
          break;
        end;

      TCompute.Sleep(1);
    end;

  Publish_Info(info);
  { The last picture stays on screen: a viewer who watched a whole film should
    see its final frame, not a black window. Only an interrupted run clears it. }
  if not gave_up then
    begin
      LockObject(raster);
      try
          raster.Reset;
      finally
          UnLockObject(raster);
      end;
      FRender_Needed := True;
    end;
  DisposeObject(sync);
  DisposeObject(player);
  FWorker_Active := False;
  { After the player and the sync tool are gone, so a reader that returns early
    cannot be using the raster while the form releases it. }
  FWorker_Done := True;
  DoStatus('worker finished');
end;

procedure T_178_ffmpeg_miniaudio_MoviePlayerForm.Stop_Playback;
begin
  if FWorker_Active then
      Log_Line('stop requested by the user');
  FUser_Paused := False;
  FSeek_Drag := False;
  FWorker_Active := False;
end;

{ ---------------------------------------------------------------------- }
{ Presentation                                                            }
{ ---------------------------------------------------------------------- }
{ One frame on screen, done by the Z draw engine only: the engine control owns
  the surface, BeginFrame sizes it to the control, the picture is queued, Render
  executes the queue and repaints the control. No paint box, no canvas drawing. }
procedure T_178_ffmpeg_miniaudio_MoviePlayerForm.Render_Surface;
begin
  if raster = nil then
      exit;
  if (pb.ClientWidth < 1) or (pb.ClientHeight < 1) then
      exit;
  pb.BeginFrame;
  { Clear first: the surface keeps its pixels between frames and a 16:9 picture
    inside a taller box only covers part of it. Without this the bars would keep
    the previous frame and the window would show ghosting after a resize. }
  pb.Engine.FillBox(pb.Engine.ScreenRectV2, DEColor(0, 0, 0, 1));
  LockObject(raster);
  try
      { A raster that has just been reset (stop pressed) must not be shown as a
        stretched single pixel: skip the copy and leave the black clear. }
      if (raster.Width > 0) and (raster.Height > 0) then
          pb.Engine.FitDrawPicture(raster, raster.BoundsRectV2,
            pb.Engine.ScreenRectV2, 1.0);
  finally
      UnLockObject(raster);
  end;
  pb.Render;
end;

{ ---------------------------------------------------------------------- }
{ UI                                                                      }
{ ---------------------------------------------------------------------- }
procedure T_178_ffmpeg_miniaudio_MoviePlayerForm.btnOpenClick(Sender: TObject);
begin
  if OpenDlg.Execute then
    begin
      pathEdit.Text := OpenDlg.FileName;
      Log_Line('picked by the open dialog: ' + OpenDlg.FileName);
      Save_Source;
    end;
end;

procedure T_178_ffmpeg_miniaudio_MoviePlayerForm.btnPlayClick(Sender: TObject);
begin
  if not FWorker_Active then
    begin
      btnPlay.Caption := 'play';
      Start_Playback;
      if FWorker_Active then
          btnPlay.Caption := 'pause';
      exit;
    end;
  FUser_Paused := not FUser_Paused;
  if FUser_Paused then
    begin
      btnPlay.Caption := 'play';
      Log_Line('paused by the user');
    end
  else
    begin
      btnPlay.Caption := 'pause';
      Log_Line('resumed by the user');
      { The frames decoded before the pause are legitimately behind the clock for
        a moment after the sound starts again; without this the status line would
        accuse the decoder of not keeping up right after every resume. }
      FLast_Seek_Tick := GetTimeTick;
    end;
end;

procedure T_178_ffmpeg_miniaudio_MoviePlayerForm.btnStopClick(Sender: TObject);
begin
  btnPlay.Caption := 'play';
  Stop_Playback;
end;

{ ---------------------------------------------------------------------- }
{ Seek by dragging the progress bar                                       }
{ ---------------------------------------------------------------------- }
{ The bar is painted by the press and by every move, and only the release is
  turned into a jump. A viewer can therefore slide to a place, see the time under
  the finger, and let go; nothing is decoded until then. }
procedure T_178_ffmpeg_miniaudio_MoviePlayerForm.Seek_Preview(const X: Integer);
var
  r: Single;
begin
  if (FSeek_Total <= 0) or (pbPos.Width <= 0) then
      exit;
  r := X / pbPos.Width;
  if r < 0 then
      r := 0;
  if r > 1 then
      r := 1;
  FSeek_Rate := r;
  pbPos.Position := Round(r * 100);
  lblRate.Caption := Format('%.2f / %.2f s', [r * FSeek_Total, FSeek_Total]);
end;

procedure T_178_ffmpeg_miniaudio_MoviePlayerForm.pbPosMouseDown(Sender: TObject;
  Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var
  info: TPlay_Info;
begin
  if not FWorker_Active then
      exit;
  LockObject(self);
  try
      info := FInfo;
  finally
      UnLockObject(self);
  end;
  { Without a duration there is nothing to jump to. }
  if info.Total <= 0 then
      exit;
  FSeek_Total := info.Total;
  FSeek_Drag := True;
  Seek_Preview(X);
end;

procedure T_178_ffmpeg_miniaudio_MoviePlayerForm.pbPosMouseMove(Sender: TObject;
  Shift: TShiftState; X, Y: Integer);
begin
  if FSeek_Drag then
      Seek_Preview(X);
end;

procedure T_178_ffmpeg_miniaudio_MoviePlayerForm.pbPosMouseUp(Sender: TObject;
  Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var
  sec: Double;
begin
  if not FSeek_Drag then
      exit;
  FSeek_Drag := False;
  Seek_Preview(X);
  if FSeek_Total <= 0 then
      exit;
  sec := FSeek_Rate * FSeek_Total;
  Log_Line(Format('seek by the bar: %.2f s of %.2f s', [sec, FSeek_Total]));
  FSeek_Target := sec;
  FLast_Seek_Tick := GetTimeTick;
  { The worker performs the jump; see the loop in Player_Work. }
  InterlockedExchange(FSeek_Request, 1);
end;

{ Sends the mouse messages a user's press-move-release puts on the progress bar,
  through the control's own window procedure instead of calling the handlers.
  A TProgressBar is a native common control, so the part worth proving is that
  LCL's dispatch reaches our OnMouseDown/OnMouseMove/OnMouseUp at all; calling
  the handlers directly would prove nothing about a real finger on the bar. }
procedure T_178_ffmpeg_miniaudio_MoviePlayerForm.Send_Bar_Messages(
  const Frac_From, Frac_To: Double);

  function Pack(const X, Y: Integer): LPARAM;
  begin
    Result := LPARAM((Y shl 16) or (X and $FFFF));
  end;

var
  y, x1, x2: Integer;
begin
  y := pbPos.ClientHeight div 2;
  x1 := Round(pbPos.ClientWidth * Frac_From);
  x2 := Round(pbPos.ClientWidth * Frac_To);
  pbPos.Perform(LM_LBUTTONDOWN, MK_LBUTTON, Pack(x1, y));
  pbPos.Perform(LM_MOUSEMOVE, MK_LBUTTON, Pack((x1 + x2) div 2, y));
  pbPos.Perform(LM_MOUSEMOVE, MK_LBUTTON, Pack(x2, y));
  pbPos.Perform(LM_LBUTTONUP, 0, Pack(x2, y));
end;

procedure T_178_ffmpeg_miniaudio_MoviePlayerForm.Publish_Info(const Value_: TPlay_Info);
begin
  LockObject(self);
  try
      FInfo := Value_;
  finally
      UnLockObject(self);
  end;
end;

procedure T_178_ffmpeg_miniaudio_MoviePlayerForm.Refresh_Info;
var
  info: TPlay_Info;
  rate: Double;
begin
  LockObject(self);
  try
      info := FInfo;
  finally
      UnLockObject(self);
  end;

  if info.Sound_Ready then
      lblBackend.Caption := Format('backend: %s / sound', [info.Backend])
  else
      lblBackend.Caption := Format('backend: %s / null clock', [info.Backend]);
  lblClock.Caption := Format('media clock: %.3f s', [info.Master]);
  if not info.Anchored then
      lblSync.Caption := 'a/v error: waiting for frames'
  else if info.Audio_Measured then
      lblSync.Caption := Format('a/v error: %.1f ms (on the card)', [info.AV * 1000])
  else
      lblSync.Caption := Format('a/v error: %.1f ms (no card)', [info.AV * 1000]);
  { -1 is the "nothing measured yet" marker, everything else is a reading. The
    texts are kept short on purpose: the info column is a fixed 290 pixels and a
    clipped line is worse than a shorter one. }
  if info.Data_Lag <> -1 then
      lblDataLag.Caption := Format('frame queue lag: %.0f ms', [info.Data_Lag * 1000])
  else
      lblDataLag.Caption := 'frame queue lag: waiting';
  lblFps.Caption := Format('fps: %.1f of %.1f', [info.Fps, info.Source_Fps]);
  lblQueue.Caption := Format('queue: video %d / audio %d',
    [info.Video_Queue, info.Audio_Queue]);
  lblDrop.Caption := Format('dropped: video %d / audio %d',
    [info.Dropped_Video, info.Dropped_Audio]);
  lblSilent.Caption := Format('silent: %d', [info.Silent_Frames]);
  lblDrift.Caption := Format('drift fixes: %d (worst %.0f ms)',
    [info.Drift_Fix, info.Drift_Worst * 1000]);
  lblBreaks.Caption := Format('timeline breaks: %d', [info.Breaks]);
  if info.Gap <> -1 then
      lblGap.Caption := Format('audio gap: %.3f s', [info.Gap])
  else
      lblGap.Caption := 'audio gap: -';

  { While the bar is held the finger owns it: writing the clock into it a hundred
    times a second would make the preview jump back under the cursor. }
  if FSeek_Drag then
    begin
      // Seek_Preview already painted bar and time.
    end
  else if info.Total > 0 then
    begin
      rate := info.Master / info.Total * 100;
      if rate < 0 then
          rate := 0;
      if rate > 100 then
          rate := 100;
      pbPos.Position := Round(rate);
      lblRate.Caption := Format('%.2f / %.2f s', [info.Master, info.Total]);
    end
  else
    begin
      pbPos.Position := 0;
      lblRate.Caption := Format('%.2f s', [info.Master]);
    end;

  if info.Finished then
    begin
      lblStatus.Caption := 'end of file';
      lblStatus.Font.Color := clNavy;
    end
  else if FUser_Paused then
    begin
      lblStatus.Caption := 'paused';
      lblStatus.Font.Color := clTeal;
    end
  else if info.Open then
    begin
      { A decoder that cannot keep up is the one real reason the picture drifts
        away from the sound on a file. Say it instead of letting the viewer
        wonder why the lips are late. }
      if (info.Master > 3) and (GetTimeTick - FLast_Seek_Tick > 2500) and
        ((Abs(info.AV) > 0.200) or
        ((info.Source_Fps > 0) and (info.Fps > 0.1) and
        (info.Fps < info.Source_Fps * 0.85))) then
        begin
          lblStatus.Caption := Format('decode cannot keep up: picture %.0f ms behind, %.1f of %.1f fps',
            [info.AV * 1000, info.Fps, info.Source_Fps]);
          lblStatus.Font.Color := clRed;
        end
      else
        begin
          lblStatus.Caption := 'playing';
          lblStatus.Font.Color := clWindowText;
        end;
    end
  else
    begin
      lblStatus.Caption := 'ready';
      lblStatus.Font.Color := clWindowText;
    end;
end;

procedure T_178_ffmpeg_miniaudio_MoviePlayerForm.Flush_Status_Queue;
var
  tmp: TStringList;
  i: Integer;
begin
  LockObject(self);
  try
      if FStatus_Queue.Count <= 0 then
          exit;
      tmp := TStringList.Create;
      tmp.Assign(FStatus_Queue);
      FStatus_Queue.Clear;
  finally
      UnLockObject(self);
  end;
  try
      for i := 0 to tmp.Count - 1 do
          Memo.Lines.Add(tmp[i]);
      { Keep the memo bounded: a film is long and an unbounded memo becomes a
        memory leak. It also makes every repaint slower, which is how a long
        play ends up with a window that no longer answers. }
      while Memo.Lines.Count > 400 do
          Memo.Lines.Delete(0);
  finally
      tmp.Free;
  end;
end;

procedure T_178_ffmpeg_miniaudio_MoviePlayerForm.fpsTimerTimer(Sender: TObject);
var
  info: TPlay_Info;
begin
  CheckThread;
  Flush_Status_Queue;
  Refresh_Info;

  { Draw only when there is something new: a picture the worker published, or a
    surface that changed size under a resize. The engine control repaints from
    its own bitmap on a window paint, so nothing else has to be invalidated. }
  LockObject(self);
  try
      info := FInfo;
  finally
      UnLockObject(self);
  end;
  if FRender_Needed or (info.Shown <> FLast_Rendered_Shown) or
    (pb.Bitmap.Width <> pb.ClientWidth) or (pb.Bitmap.Height <> pb.ClientHeight) then
    begin
      FRender_Needed := False;
      FLast_Rendered_Shown := info.Shown;
      Render_Surface;
    end;

  if FUi_Mode then
      Ui_Step_Tick;

  if FAutoRun_Seconds > 0 then
    begin
      { Unattended run: start by itself, stop by itself. }
      if FAutoRun_Tick = 0 then
          FAutoRun_Tick := GetTimeTick;
      { Checked twice a second, not on every tick: the resolver reports through
        DoStatus, and calling it a hundred times a second would bury the log
        under its own message. }
      if (FAuto_Check_Tick = 0) or (GetTimeTick - FAuto_Check_Tick > 500) then
        begin
          FAuto_Check_Tick := GetTimeTick;
          FAuto_Source_Ok := Resolve_Source(pathEdit.Text) <> '';
        end;
      if not FAuto_Source_Ok then
        begin
          { Nothing openable: sitting out the whole run time behind an empty
            window is what a missing _media.txt looked like from the outside. }
          if GetTimeTick - FAutoRun_Tick > 3000 then
            begin
              Log_Line('auto run: no media file to play, closing');
              Close;
            end;
        end
      else if (not FAuto_Started) and (GetTimeTick - FAutoRun_Tick > 800) then
        begin
          FAuto_Started := True;
          FAuto_Play_Tick := GetTimeTick;
          Log_Line(Format('auto run: playing for %d s', [FAutoRun_Seconds]));
          btnPlayClick(nil);
        end
      else if FAuto_Started and
        (GetTimeTick - FAuto_Play_Tick > DWord(FAutoRun_Seconds) * 1000) then
        begin
          Log_Line('auto run: time is up, stopping');
          Close;
        end;
    end;
end;

{ Drives the real controls for a self test: play, pause, resume, seek by
  dragging the bar, resize, stop, close; one screenshot per step. Every step uses
  the same code path a user's click takes. }
procedure T_178_ffmpeg_miniaudio_MoviePlayerForm.Ui_Step_Tick;
var
  info: TPlay_Info;
  elapsed: TTimeTick;
begin
  elapsed := GetTimeTick - FUi_Step_Tick;
  case FUi_Step of
    0:
      if GetTimeTick - FUi_Step_Tick > 900 then
        begin
          DoStatus('ui step 1: press play on "%s"', [pathEdit.Text]);
          btnPlayClick(nil);
          FUi_Step := 1;
          FUi_Step_Tick := GetTimeTick;
        end;
    1:
      if elapsed > 7000 then
        begin
          LockObject(self);
          try
              info := FInfo;
          finally
              UnLockObject(self);
          end;
          Save_Window_Png(Artifact_Prefix + '_ui_1_playing.png');
          DoStatus('ui step 2: playing at %.3f s, av %.1f ms, lag %.3f, fps %.1f ' +
            '-> screenshot 1, press play again to pause',
            [info.Master, info.AV * 1000, info.Data_Lag, info.Fps]);
          btnPlayClick(nil);
          FUi_Step := 2;
          FUi_Step_Tick := GetTimeTick;
        end;
    2:
      if elapsed > 2500 then
        begin
          LockObject(self);
          try
              info := FInfo;
          finally
              UnLockObject(self);
          end;
          Save_Window_Png(Artifact_Prefix + '_ui_2_paused.png');
          DoStatus('ui step 3: paused, clock still at %.3f s -> screenshot 2, press play to resume',
            [info.Master]);
          btnPlayClick(nil);
          FUi_Step := 3;
          FUi_Step_Tick := GetTimeTick;
        end;
    3:
      if elapsed > 5000 then
        begin
          LockObject(self);
          try
              info := FInfo;
          finally
              UnLockObject(self);
          end;
          Save_Window_Png(Artifact_Prefix + '_ui_3_resumed.png');
          DoStatus('ui step 4: resumed at %.3f s, av %.1f ms, lag %.3f -> screenshot 3, ' +
            'now press the bar at 55 %',
            [info.Master, info.AV * 1000, info.Data_Lag]);
          { Same path a user takes: press on the bar, slide to the wanted place
            and let go there. The messages go to the control, so the bar's own
            mouse dispatch is what produces the jump. }
          Send_Bar_Messages(0.55, 0.70);
          FUi_Step := 4;
          FUi_Step_Tick := GetTimeTick;
        end;
    4:
      if elapsed > 2500 then
        begin
          LockObject(self);
          try
              info := FInfo;
          finally
              UnLockObject(self);
          end;
          Save_Window_Png(Artifact_Prefix + '_ui_4_seek.png');
          DoStatus('ui step 5: after the jump clock %.3f s, av %.1f ms, lag %.3f ' +
            '-> screenshot 4, now grow the window',
            [info.Master, info.AV * 1000, info.Data_Lag]);
          { Grow the window the way the maximize button does. LCL recomputes the
            anchors on the resize, so the picture area grows with it. }
          Width := 1320;
          Height := 860;
          FUi_Step := 45;
          FUi_Step_Tick := GetTimeTick;
        end;
    45:
      if elapsed > 900 then
        begin
          { Layout audit: the numbers, not the eyes. A window that grew while its
            controls stayed at the old size is easy to miss on a screenshot. }
          Log_Line(Format('layout: client %dx%d video %dx%d ' +
            'info %dx%d memo %dx%d status %dx%d',
            [ClientWidth, ClientHeight,
            pb.Width, pb.Height,
            PanelInfo.Width, PanelInfo.Height,
            Memo.Width, Memo.Height,
            PanelStatus.Width, PanelStatus.Height]));
          Save_Window_Png(Artifact_Prefix + '_ui_5_resized.png');
          DoStatus('ui step 6: window %dx%d -> screenshot 5, press stop and close',
            [Width, Height]);
          btnStopClick(nil);
          FUi_Step := 6;
          FUi_Step_Tick := GetTimeTick;
        end;
    6:
      if elapsed > 800 then
        begin
          FUi_Step := 7;
          Close;
        end;
  end;
end;

{ Copies the window into a PNG. TControl.PaintTo cannot be used: the engine
  control paints its own bitmap, and an off-screen canvas of the whole form does
  not include it. PrintWindow on a layered window comes back without the video
  too, so the pixels are taken from the screen itself, which is exactly where the
  user looks at them. }
procedure T_178_ffmpeg_miniaudio_MoviePlayerForm.Save_Window_Png(const FileName: string);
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
  { Raise the window and give the compositor a moment: a BitBlt taken while the
    player still runs behind another application returns the last presented
    frame, which is how a self test once produced five screenshots of the same
    first second of the film. }
  SetWindowPos(Wnd, HWND_TOPMOST, 0, 0, 0, 0,
    SWP_NOMOVE or SWP_NOSIZE or SWP_SHOWWINDOW);
  SetForegroundWindow(Wnd);
  BringWindowToTop(Wnd);
  Invalidate;
  TCompute.Sleep(150);
  GetWindowRect(Wnd, R);
  W := R.Right - R.Left;
  H := R.Bottom - R.Top;
  if (W <= 0) or (H <= 0) then
      exit;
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
      { Another topmost window would be copied over the picture and the shot
        would show its pixels instead of ours. }
      SetWindowPos(Wnd, HWND_TOPMOST, 0, 0, 0, 0,
        SWP_NOMOVE or SWP_NOSIZE or SWP_NOACTIVATE);
      TCompute.Sleep(60);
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

procedure T_178_ffmpeg_miniaudio_MoviePlayerForm.DoFormClose(Sender: TObject;
  var Action: TCloseAction);
var
  t0, t_close: TTimeTick;
begin
  { The picture exists in the window only while playback runs, so the screenshot
    goes first, then the worker is stopped and the log is written with all of its
    closing lines. }
  t_close := GetTimeTick;
  try
      Save_Window_Png(Artifact_Prefix + '_screen.png');
  except
    on e: Exception do
        DoStatus('could not write the screenshot: %s', [e.Message]);
  end;
  Log_Line(Format('close: screenshot done after %d ms', [GetTimeTick - t_close]));
  FWorker_Active := False;
  FUser_Paused := False;
  { Only wait when a worker was actually started. A close with no film loaded
    used to sit here for the full two seconds, waiting for a flag that no worker
    would ever raise - visible to the user as a window that would not go away. }
  if FWorker_Started then
    begin
      t0 := GetTimeTick;
      { Watch the worker's own flag, not TCompute.TotalTask: the pool only drops
        its task count when it reaps the task, measured at about one second after
        the last worker line. The worker raises FWorker_Done after it has released
        the player, so the raster is safe to free the moment this loop ends. }
      while (not FWorker_Done) and (GetTimeTick - t0 < 2000) do
          CheckThread(5);
      if not FWorker_Done then
          Log_Line('worker still busy 2 s after stop, closing the window anyway');
    end;
  CheckThread(10);
  Flush_Status_Queue;
  Log_Line(Format('--- window closed --- %d ms in close', [GetTimeTick - t_close]));
  { Everything above is queued. The message loop ends right after this returns,
    and nothing would flush the queue after that. }
  Log_Flush;
  { The inherited handler frees the form through the application's own release
    queue, so the destroy below runs while the message loop is still alive. }
  Action := caFree;
end;

procedure T_178_ffmpeg_miniaudio_MoviePlayerForm.FormCreate(Sender: TObject);
var
  s: string;
  D: Integer;
begin
  FLog_Queue := TStringList.Create;
  FLog_Queue_Lock := TCritical.Create('178q');
  FLog_Writer_Stop := 0;
  FLog_Writer_Done := False;
  FLog_Dropped := 0;
  FStatus_Queue := TStringList.Create;
  raster := NewRaster();
  FVideo_Width := pb.ClientWidth;
  FVideo_Height := pb.ClientHeight;
  FWorker_Active := False;
  FWorker_Started := False;
  FWorker_Done := False;
  FSeek_Drag := False;
  FSeek_Request := 0;
  FLast_Seek_Tick := GetTimeTick;
  FAuto_Source_Ok := True;
  FAuto_Check_Tick := 0;
  FUser_Paused := False;
  FLast_Rendered_Shown := -1;
  FRender_Needed := True;

  { Every library status line (and every line this demo emits while playing)
    comes through this hook. It is installed after the log objects exist, so the
    very first line ("Z.FFMPEG inited") is not lost. }
  AddDoStatusHook(self, DoStatus_backcall);

  { -ui: drive the controls and screenshot every step. -auto:<seconds>: play the
    film from _media.txt for that long, then close. }
  s := ParamStr(1);
  if SameText(Copy(s, 1, 6), '-auto:') then
    begin
      FAutoRun_Seconds := umlStrToInt(Copy(s, 7, MaxInt), 15);
      FUi_Mode := False;
    end
  else
      FUi_Mode := SameText(Copy(s, 1, 3), '-ui');
  D := 1;
  while D <= ParamCount do
    begin
      s := ParamStr(D);
      if SameText(Copy(s, 1, 7), '-device') then
          FForce_Device_Clock := True;
      inc(D);
    end;

  Load_Source;
  pathEdit.Text := FSource;
  { The run log is per run: it is appended to while the program works, so it must
    start empty. No other file is opened for diagnosis. }
  try
    if FileExists(Run_Log_File) then
        SysUtils.DeleteFile(Run_Log_File);
  except
    { A read only folder must not stop the player from starting. }
  end;
  Log_Line('--- movie player started, exe dir ' + ExtractFilePath(ParamStr(0)) + ' ---');
  { The writer starts after the file is cleared and before the first line is
    queued, so no line can be written into the previous run's file. }
  if not FLog_Writer_Done then
      TCompute.RunM_NP(Log_Writer_Work);
  Log_Line('media file: ' + FSource);

  if FUi_Mode or (FAutoRun_Seconds > 0) then
    begin
      FUi_Step := 0;
      FUi_Step_Tick := GetTimeTick;
      if FSource <> '' then
          pathEdit.Text := FSource;
    end;
end;

destructor T_178_ffmpeg_miniaudio_MoviePlayerForm.Destroy;
begin
  { The form is freed while the message loop is still alive, so the Z objects that
    hold a surface are released here, in a defined order, and each step is on disk
    in case one of them fails. }
  Log_Line('destroy: begin');
  { Unhook first: a library thread that reports something during the teardown
    would otherwise call into a form that is going away. }
  RemoveDoStatusHook(self);
  { The window can still be repainted while it goes away. A paint reaching the
    picture after the raster is released would read freed memory, so the timer
    stops first and the surface is dropped with it. }
  fpsTimer.Enabled := False;
  DisposeObject(raster);
  raster := nil;
  Log_Line('destroy: raster released');
  FreeAndNil(FStatus_Queue);
  { The inherited destructor tears down the LCL internals; if that fails the trace
    must still say what happened, so the log queue stays alive until it has run. }
  Log_Line('destroy: before inherited');
  try
      inherited Destroy;
      Log_Line('destroy: inherited done');
  except
    on e: Exception do
        Log_Line('destroy: inherited raised ' + e.ClassName + ': ' + e.Message);
  end;
  { Nothing may queue a line after this point. }
  Log_Flush;
  if FLog_Writer_Done then
    begin
      FreeAndNil(FLog_Queue_Lock);
      FreeAndNil(FLog_Queue);
    end;
end;

initialization
  { Z.DrawEngine.LCL.Control registers its components for the editor but not for
    the class registry, and the .lfm names the class directly, so stream it here.
    Qualified: FPC's Windows unit also has a RegisterClass(TSomeWindowClass). }
  Classes.RegisterClass(TDrawEngineLCLControl);
end.
