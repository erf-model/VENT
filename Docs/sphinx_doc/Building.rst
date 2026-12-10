Building
========

VENT builds with CMake. It adds ERF as a subproject, so every
`ERF build option <https://erf.readthedocs.io/en/latest/buildingSystems.html>`__ works unchanged.
The executable is ``<build>/ERF/Exec/erf_exec``.

Source
------

ERF is a git submodule (``Submodules/ERF``) with its own submodules. A full clone:

.. code-block:: bash

   git clone --recursive https://github.com/erf-model/VENT.git

VENT needs only AMReX, and googletest for the unit tests. A lighter checkout:

.. code-block:: bash

   git clone https://github.com/erf-model/VENT.git && cd VENT
   git submodule update --init Submodules/ERF
   git -C Submodules/ERF submodule update --init Submodules/AMReX Submodules/googletest

Configurations
--------------

.. tab-set::

   .. tab-item:: CPU with MPI

      Runs the case in ``Exec/Registration``.

      .. code-block:: bash

         cmake -S . -B cmake-build -DERF_ENABLE_MPI=ON
         cmake --build cmake-build -j

   .. tab-item:: With the tests

      Registers the regression tests and builds the unit tests (:doc:`RegressionTests`).

      .. code-block:: bash

         cmake -S . -B cmake-build -DERF_ENABLE_MPI=ON -DERF_ENABLE_TESTS=ON \
               -DERF_ENABLE_UNIT_TESTS=ON
         cmake --build cmake-build -j

   .. tab-item:: GPU

      One of ERF's back ends, with the architecture options ERF documents.

      .. code-block:: bash

         cmake -S . -B cmake-build -DERF_ENABLE_MPI=ON -DERF_ENABLE_CUDA=ON
         cmake --build cmake-build -j

      ``ERF_ENABLE_HIP`` and ``ERF_ENABLE_SYCL`` select the other two. GPU status is listed
      under :ref:`sec:LimitsBuild`.

CMake options
-------------

.. list-table::
   :header-rows: 1
   :widths: 26 54 20
   :class: inputs

   * - Option
     - Effect
     - Default
   * - ``ERF_ENABLE_MOVING_BODIES``
     - ERF's actuator core and structure coupling, which VENT's model (structure model
       ``vent``) registers with. Must stay ON.
     - ON
   * - ``ERF_ENABLE_TESTS``
     - Registers VENT's regression tests (:doc:`RegressionTests`); ERF's suite is not registered.
       Also builds ``amrex_fcompare`` and makes the build an AMReX testing build (new data
       filled with signaling NaNs; ``-DAMReX_TESTING=OFF`` overrides this), so use a build
       without tests for production runs. Needs ERF's internal AMReX.
     - OFF
   * - ``ERF_ENABLE_UNIT_TESTS``
     - Builds ERF's GoogleTest executables with VENT's unit tests in them. The default is taken
       on the first configure of a build folder; give it explicitly when reconfiguring.
     - ``ERF_ENABLE_TESTS``
   * - ``ERF_TEST_NRANKS``
     - MPI ranks of each regression test. A positive whole number.
     - 2
   * - ``VENT_ERF_DIR``
     - ERF source tree to build against. Must hold ``CMake/BuildERFExe.cmake`` and ERF's
       structure coupling.
     - ``Submodules/ERF``

Configure stops with a message when a value is invalid.

GNU Make
--------

``Exec/GNUmakefile`` builds ERF with ``STRUCTURE_HOME`` set to VENT's ``Coolers``. Run
``make -j`` in ``Exec``. GNU Make is not tested in CI.

.. list-table::
   :header-rows: 1
   :widths: 26 54 20
   :class: inputs

   * - Variable
     - Effect
     - Default
   * - ``USE_MOVING_BODIES``
     - ERF's structure coupling, which VENT's model registers with.
     - TRUE
   * - ``USE_MPI``
     - Builds with MPI.
     - TRUE
   * - ``TEST``, ``USE_ASSERTION``
     - An AMReX testing build with assertions on.
     - TRUE
   * - ``COMP``
     - Compiler family.
     - ``gnu``

Updating ERF
------------

VENT builds against the submodule's commit. To move it:

.. code-block:: bash

   git -C Submodules/ERF fetch origin development
   git -C Submodules/ERF checkout <commit>
   git -C Submodules/ERF submodule update --init Submodules/AMReX Submodules/googletest
   git add Submodules/ERF

A weekly CI run builds against the head of ERF ``development``, so an upstream change that
affects VENT shows up before the submodule moves. Its job names end in ``ERF development``.

Continuous integration
----------------------

The workflows build VENT with the submodule's ERF and run only VENT's tests. All builds are
double precision.

.. list-table::
   :header-rows: 1
   :widths: 24 42 34

   * - Workflow
     - Builds
     - Runs
   * - ``Linux CPU``
     - GCC 11, Clang 15; MPI
     - regression and unit tests
   * - ``Linux GPU``
     - CUDA 12.2, HIP ROCm 6.3.2, oneAPI SYCL
     - compile only
   * - ``Style``, ``Lint``
     - (none)
     - tabs, trailing whitespace, codespell; actionlint, shellcheck
   * - ``DocHTML -- Build``
     - these pages
     - ``sphinx-build -W``; deploys from ``development`` when the repository variable ``VENT_PUBLISH_DOCS`` is ``true``

A compiler warning in a VENT file fails the build job. In the GCC job, warnings in ERF files
and linker warnings also fail it. ``.github/workflows/scripts/build_report.sh`` applies these
rules. ``.github/workflows/scripts/run_unit_tests.sh`` fails if one of VENT's unit-test suites is
not linked in.

Platforms that are not built are listed under :ref:`sec:LimitsBuild`.
