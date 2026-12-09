.. _sec:VentCoupling:

How the coupling works
======================

VENT puts data center cooling equipment into an ERF flow through ERF's
`structure coupling <https://erf.readthedocs.io/en/latest/theory/StructureCoupling.html>`__: the
interface GALE's turbines and FLARE's conductors and towers also use. ERF supplies the flow at
the start of each step; a model returns sources that ERF adds to the air.

The model ``vent`` is registered and called, and returns no sources.

The calls ERF makes
-------------------

ERF calls the model at the times it calls every structure model.

.. list-table::
   :header-rows: 1
   :widths: 28 36 36

   * - Call
     - When
     - What the model does
   * - constructor
     - once, when ERF starts
     - nothing; it reads no inputs
   * - ``level``
     - whenever ERF needs the model's level
     - returns level 0
   * - ``initialize``
     - once the mesh and the initial state, or the checkpoint, exist
     - on a restart, reads and checks the record; prints one line
   * - ``advance``
     - once per step of the model's level, before the Runge-Kutta stages
     - counts the step
   * - ``support``
     - after each ``advance``, when the run has a level finer than the model's
     - returns no boxes
   * - ``add_momentum_sources``
     - at every Runge-Kutta stage of the model's level, and when ERF writes a checkpoint
     - adds nothing
   * - ``write_checkpoint``
     - each time ERF writes a checkpoint
     - writes ``vent/Header`` on the I/O rank
   * - ``finalize``
     - once, when the run ends normally
     - prints one line

Because the model adds nothing at any stage, the momentum sources are those of the run without
the model. The model couples to level 0, so ERF has no coarser level to restrict a source onto. The regression test ``VENT_Skeleton_NoEffect`` checks that the two
plotfiles are identical (:doc:`../RegressionTests`).

.. dropdown:: Reading the record on a restart

   The I/O rank decides whether ``vent/Header`` exists and broadcasts the answer, and the file's
   contents are read on the I/O rank and broadcast. Every rank then takes the same branch, also
   on a file system that not all ranks see alike.

Code layout
-----------

- ``Coolers/VENT_Model.cpp`` is the structure model ``vent``. It is compiled in as any structure
  model is (``Coolers/ERFStructureModel.cmake``, ``Coolers/Make.package``) and selected with
  ``erf.structures.model = vent``.
- ``Coolers/Tests/Unit`` holds the model's GoogleTest files, built into ERF's ``erf_unit_tests``.
- ``Source/MovingBodies/Coupling`` in ERF is the structure coupling: the interface
  (``ERF_StructureModel.H``) and the registry. VENT uses it unchanged.
- ``Exec`` holds the cases, one folder each; ``Tests`` registers them with CTest.
