# Z.FFMPEG.DataMarshal.pas - port notes (old unit 1283 lines)

## What it is
A storage layer, not a decoder: fragments of video are stored in a ZDB2
database as records `[sequence id 8][head][body]`, the head carrying
source/clip/PSF/frame range/time range. All decoding stays in the other units,
so the port touched only ZDB2 semantics and logic defects, no FFmpeg API.

Two entry points per stream:
* `Add_Video_Data(Source, clip, PSF, frame ids, time range, body)` - body stream
  ownership moves to the engine (async save frees it).
* `Add_Video_Data(pack)` - pack is `[head][body]`, same ownership rule.

Queries use the minute-bucket index `Time_Search_Optimize`, filtered by
`Can_Load and First_Operation_Ready`. A fragment only becomes queryable after
its first save: call `Flush(True)` (or wait) before querying new data.

## Defects found and fixed
1  **Query missed fragments that contain the window.** All three range queries
   asked "is Begin inside the window or is End inside it". A fragment spanning
   the whole window has neither end inside and was dropped. Replaced by an
   overlap test `Begin <= End_Time and End >= Begin_Time`.
2  `Sync_Get_H264_Head_And_Data` read `tmp.PosAsPtr(8)` unconditionally; a
   record that was not persisted yet (or shorter than the id) produced an
   access violation. Now requires `Size > 8`, otherwise returns nil.
3  `Add_Video_Data` accepted PSF <= 0 or a reversed time range; such a head
   poisons `Frame_ID_As_Time` and every query. Both overloads now validate and
   report a status line instead of adding.
4  The packed overload decoded the head *after* the engine had already
   allocated a fragment, so a corrupt pack left a headless record. It now
   decodes into a temporary head, validates, and only then adds.
5  `Extract_Video_Data_Pool` rebuilt the sequence and time indexes but **not**
   the two analysis pools: calling it twice doubled every count. All four
   indexes are cleared before the rebuild.
6  `Clear` left the derived indexes untouched (stale counts, dangling time
   spans) and returned early when the engine was already empty. It now clears
   all four indexes and resets the sequence counter.
7  `Update_Analysis_Data` never set `Update_Analysis_Data_Is_Busy`, so the
   "already running" guard never fired and concurrent passes raced on the
   shared fields. The flag is set under `Critical`; the worker clears it in a
   `finally`, and a failed pass disposes its temporary pools.
8  `Query_Result_Clip_Tool.Extract_Source/Extract_clip` iterated the analysis
   pool while extracting with `removed_ = True`, which deletes keys from that
   very pool. Both walk a `GetKeyArry` snapshot now.
9  Sequence ids: after a reopen the counter restarted from the last id seen in
   the loaded list, and `Add` could reuse an id already present in the pool.
   `Next_Free_Sequence_ID` skips occupied ids. Reopening without
   `Extract_Video_Data_Pool` still cannot know the stored ids, so `BuildOrOpen`
   now prints an explicit warning.
10 `Frame_ID_As_Time` divided by PSF without a guard (0/0 on a zero-PSF head);
    `Get_Time_Tick_Long` could return a negative value into an unsigned type.
11 Loader callbacks decoded a record without a length check; truncated records
    are now reported and skipped instead of read past the end.
12 All three queries swallowed exceptions with an empty `except` block, hiding
    real failures. They now report through `DoStatus`.

## Build notes
* FPC needs `{$MODESWITCH NestedProcVars}` for the nested procedure types that
  `Parallel_For_P` / `TCompute.Sync` expect; without it the callbacks are
  rejected as "incompatible calling convention". No `Z.Define.inc` include.
* Unit is otherwise unchanged API-wise: every public name and signature of the
  4.0 version still exists.

## Test (ffmpeg_test/datamarshal_test)
`datamarshal_test` failures=0. It builds a memory database, checks counters and
analysis, proves the containing-window query, the point query, packed add and
body round-trip, a file database reopen with `Extract_Video_Data_Pool`, a
unique sequence id after reopen, a second extraction not doubling analysis,
`Clear` emptying the indexes, rejection of invalid heads and sequence restart.

Database file lives in `ffmpeg_test/datamarshal_test/db/`; log in
`ffmpeg_test/datamarshal_test/reports/datamarshal_test.log`.

13 `Clear(True)` ignored `Remove(True)`'s result. Removal is refused while a
   fragment is busy and the unlink happens through the recycle pool, so the old
   code could clear all indexes while the fragments were still there. It now
   retries with `Wait_Busy_task` + `Check_Recycle_Pool`, and if fragments
   survive it reports and leaves the indexes untouched.
14 `TZDB2_FFMPEG_Data.Destroy` decremented the analysis counters with
   `IncValue(..., -1)`, which leaves an empty key behind; `Extract_*` then loops
   over nothing. `DecValue` removes the key on the last fragment and reports a
   size underflow instead of hiding one.

## Closing pass (2026-11-27)
* `BuildOrOpen` rebuilds the sequence index on its own when the database has
  fragments but the local pool is empty (`Ensure_Index_After_Build`), so the
  next `Add_Video_Data` cannot reuse an id. The earlier build only printed a
  warning and left the collision possible.
* `Clear(True)` on a memory database falls back to a plain clear: a memory
  engine has no persistent store to unlink, so "delete" and "clear" mean the
  same thing there. Previously the call reported that nothing was removed.
* `FEngine_Is_Memory` records which build path is active; it is set by
  `BuildMemory`/`BuildOrOpen` and reset in the constructor.
* datamarshal_test remains 32 checks (the memory clear check replaced the
  former Clear(False) check), failures=0.
