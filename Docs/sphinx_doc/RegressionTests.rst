Regression tests
================

VENT registers its CTest suite with ``-DERF_ENABLE_TESTS=ON`` (see :doc:`Building`). The input
decks are in ``Exec``, one directory per case with a README and the case's test driver. The
tests run in an MPI or a serial build and need ``bash``. ERF's own regression suite is not registered in a VENT build.

Running
-------

.. code-block:: bash

   ctest --test-dir cmake-build/Tests -L vent             # the regression tests
   .github/workflows/scripts/run_unit_tests.sh cmake-build/ERF/Tests/Unit/erf_unit_tests

How the tests check results
---------------------------

The tables below name these checks instead of describing them again.

- **Identical plotfile**: two runs of the same executable are compared with ``fcompare`` and no
  tolerance. Any difference in any variable fails the test. The tests therefore need no stored
  gold files.
- **Log line**: the run's output must hold the model's line exactly.
- **Record**: the checkpoint's ``vent/Header`` must be the version-1 record of zero units
  (:ref:`sec:VentCheckpoint`).
- **Restart parity**: the deck runs straight to step 8, and again from the step-4 checkpoint
  to step 8. The plotfiles must be identical. In an MPI build the first run uses
  ``ERF_TEST_NRANKS`` ranks (2 by default) and the restart one rank more, so the record is
  read on another rank count than wrote it and by ranks that do not read the file. A build
  without MPI uses one rank for both. On a machine with fewer cores than the restart's rank
  count, Open MPI needs ``-DMPIEXEC_PREFLAGS=--oversubscribe``, as VENT's CI sets on its
  two-core runners.
- **Abort**: the restart must stop with a message naming the file.

Registration
------------

ERF's advecting isentropic vortex runs for eight steps on a 48 x 48 x 4 mesh in four boxes with
the model selected. The model has no cooler units and must not change the flow. In this flow
the vertical velocity is zero and the potential temperature is uniform; the comparison has no
tolerance, so a change in either would still fail it. The driver is
``Exec/Registration/registration_test.sh``.

.. list-table::
   :header-rows: 1
   :widths: 40 60

   * - Test
     - Checks
   * - ``VENT_Registration_Run``
     - Log lines at start-up and at the end, with 8 steps. Record in ``chk00004`` and ``chk00008``.
   * - ``VENT_Registration_NoEffect``
     - Identical plotfile at step 8 against the same deck without ``erf.structures.model``, run straight and restarted from the step-4 checkpoint written with the model. The reference runs must hold no line from the model.
   * - ``VENT_Registration_RestartParity``
     - Restart parity. Log lines name the checkpoint and report 4 steps.
   * - ``VENT_Registration_RestartAbort``
     - Abort for a checkpoint without the record, with ``version 2``, with ``units 3``, and for records that cannot be read: another title, a misspelt key, a missing value, an empty file.

Test location: `Registration <https://github.com/erf-model/VENT/tree/development/Exec/Registration>`__

Unit tests
----------

The unit tests are built into ERF's ``erf_unit_tests`` (``Coolers/ERFStructureModel.cmake``) and
reach the model by its registered name, as ERF does.

.. list-table::
   :header-rows: 1
   :widths: 40 60

   * - Test
     - Checks
   * - ``VentModel.IsRegisteredAsVent``
     - The executable holds a model registered as ``vent``. It supports restart, couples to level 0, and claims no support boxes and no plotfile fields.
   * - ``VentModel.AddsNothingToTheMomentumSources``
     - Momentum sources filled with known values come back unchanged from the model's call.
