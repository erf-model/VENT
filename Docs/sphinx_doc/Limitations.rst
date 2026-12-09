Limitations
===========

This page collects what a VENT run requires, what it does not support, and what is not built or
tested. It describes the repository skeleton.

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

The skeleton has no requirement on the solver, the time step, the mesh or the levels: it reads
nothing from the flow.

What the model does not do
--------------------------

.. list-table::
   :header-rows: 1
   :widths: 30 70

   * - Item
     - Detail
   * - No cooler units
     - The model places no units, samples no inlet temperature and adds no momentum source. The
       flow is that of the same run without the model.
   * - No heat source
     - ERF's structure coupling hands a model the conserved state (density and density times
       potential temperature) at each step, so a model can sample temperature. It has a call
       for momentum sources only; a model cannot yet add heat to the air.
   * - No plotfile fields
     - The model lists no variables for ERF's plotfiles.
   * - One structure model per run
     - ERF selects a single structure model, so ``vent`` cannot run together with another one
       (GALE's turbines, for example).

Mesh and refinement
-------------------

- The model couples to the finest level of the run.
- With no units it claims no region of the mesh, so ERF's check that no finer level covers a
  structure model has nothing to refuse.

Restart
-------

- The record holds a format version and the number of units. It holds no flow data.
- The step count in the end-of-run line is not checkpointed: it counts the steps of the
  current run.
- A restart on another rank count is supported and tested (:doc:`RegressionTests`).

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
     - CI builds do not enable ``ERF_ENABLE_FFT``. The skeleton case uses the compressible
       solver and does not need it.
