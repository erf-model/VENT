# Registration

## Purpose

Shows that VENT's structure model `vent` is compiled into `erf_exec`, is called by ERF every
step, and writes and reads its own record in ERF's checkpoint. The model has no cooler units,
so it must not change the flow.

The flow is derived from ERF's advecting isentropic vortex
(`Submodules/ERF/Exec/RegTests/IsentropicVortex/inputs_advecting`): one level, a 48 x 48 x 4
mesh in four boxes, a step of 0.0001 s and 8 steps. It is used here only as a flow that is not
at rest and needs no problem-specific source file. The vertical velocity is zero and the
potential temperature is uniform in it; the comparisons have no tolerance, so a change in
either would still fail them.

## Files

| File | Contents |
|---|---|
| `inputs_registration` | The deck. Its last line, `erf.structures.model = vent`, selects VENT's model. |
| `registration_test.sh` | The test driver of the four CTests below. |

## Data

None. The case uses no external data.

## How to run

```bash
mpiexec -n 2 <build dir>/ERF/Exec/erf_exec inputs_registration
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
| `VENT_Registration_Run` | The two log lines above, with 8 steps, and `vent/Header` in `chk00004` and `chk00008`. |
| `VENT_Registration_NoEffect` | `plt00008` is identical (fcompare, zero tolerance) to that of the same deck without `erf.structures.model`, run straight and restarted from the `chk00004` written with the model. |
| `VENT_Registration_RestartParity` | A restart from `chk00004`, on one rank more than the first run in an MPI build, gives a `plt00008` identical to the uninterrupted run's, and the model reports 4 steps. |
| `VENT_Registration_RestartAbort` | A restart stops with a message that names the file when `vent/Header` is missing, has another version, holds another number of units, or cannot be read (another title, a misspelt key, a missing value, an empty file). |
