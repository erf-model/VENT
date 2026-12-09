Limitations
===========

This page collects what a VENT run requires, what it does not support, and what is not built or
tested.

Run requirements
----------------

.. list-table::
   :header-rows: 1
   :widths: 30 70

   * - Requirement
     - Detail
   * - Model selected by name
     - ``erf.structures.model = vent``. ERF stops the run when the executable holds no model of
       that name.
   * - Restart from a checkpoint with the record
     - A restart with the model selected needs ``<checkpoint>/vent/Header`` with version 1
       (:ref:`sec:VentCheckpoint`).

The model has no requirement on the solver, the time step, the mesh or the levels: it reads
nothing from the flow.

Structure models
----------------

ERF selects a single structure model per run, so ``vent`` cannot run together with another one
(GALE's turbines, for example).

Mesh and refinement
-------------------

- The model couples to level 0, also in a run with finer levels.

Restart
-------

- The record holds a format version and the number of units. It holds no flow data.
- The step count in the end-of-run line is not checkpointed: it counts the steps of the
  current run.
- The record is read on any rank count. In an MPI build the restart test compares plotfiles
  with no tolerance on another rank count (:doc:`RegressionTests`). This holds for the
  compressible solver. With the anelastic solver, ERF runs on different rank counts differ at
  round-off, with or without the model.

.. _sec:LimitsBuild:

Build and platforms
-------------------

.. list-table::
   :header-rows: 1
   :widths: 30 70

   * - Item
     - Status
   * - Linux, GCC 11 and Clang 15, MPI
     - Built and tested in CI.
   * - CUDA, HIP, SYCL
     - Compiled and linked in CI. No test runs on a device: the hosted runners have no GPU.
   * - Windows, macOS
     - Not built in CI.
   * - Single precision
     - Not built in CI.
   * - GNU Make
     - ``Exec/GNUmakefile`` is provided. Not tested in CI.
   * - FFT solver
     - CI builds do not enable ``ERF_ENABLE_FFT``. The case in ``Exec/Skeleton`` uses the compressible
       solver and does not need it.
