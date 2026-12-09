# Skeleton

## Purpose

Shows that VENT's structure model `vent` is compiled into `erf_exec`, is called by ERF every
step, and writes and reads its own record in ERF's checkpoint. The model has no cooler units
yet, so it must not change the flow.

The flow is ERF's advecting isentropic vortex
(`Submodules/ERF/Exec/RegTests/IsentropicVortex/inputs_advecting`) on a 48 x 48 x 4 mesh in
four boxes, run for 8 steps. It is used here only as a flow that is not at rest and needs no
problem-specific source file.

## Files

| File | Contents |
|---|---|
| `inputs_skeleton` | The deck. Its last line, `erf.structures.model = vent`, selects VENT's model. |

The test driver is `Tests/skeleton_test.sh`; it is shared by the four CTests below.

## Data

None. The case uses no external data.

## How to run

```bash
mpiexec -n 2 <build dir>/ERF/Exec/erf_exec inputs_skeleton
```

The run takes a few seconds.

## Expected Results

The log holds one line from `initialize` and one from `finalize`:

```
VENT: structure model vent on level 0, 0 cooler units
VENT: finished at t = 0.0008 after 8 steps of this run
```

Each checkpoint holds `vent/Header`:

```
VENT checkpoint
version 1
units 0
```

## CTest

| Test | What it checks |
|---|---|
| `VENT_Skeleton_Run` | The two log lines above, with 8 steps, and `vent/Header` in `chk00004` and `chk00008`. |
| `VENT_Skeleton_NoEffect` | `plt00008` is identical (fcompare, zero tolerance) to that of the same deck without `erf.structures.model`. |
| `VENT_Skeleton_RestartParity` | A restart from `chk00004`, on one rank, gives a `plt00008` identical to the uninterrupted run's, and the model reports 4 steps. |
| `VENT_Skeleton_RestartAbort` | A restart from a checkpoint without `vent/Header`, and one with another version, stop with a message that names the file. |
