VENT
====

VENT is a plugin for the
`Energy Research and Forecasting (ERF) <https://github.com/erf-model/ERF>`__
atmospheric code. Its aim is data center campus heat rejection: how much of the
heat that a campus's coolers reject returns to their own inlets during a heat
event, and what that does to cooling margin and facility power.

**Status: repository skeleton.** VENT registers a structure model named
``vent`` with ERF. The model has no cooler units yet and does not change the
flow. The cooler model is planned in later pull requests.

VENT takes ERF as a git submodule (``Submodules/ERF``) and changes no ERF file,
so the atmospheric core, build system and inputs are ERF's own.
`GALE <https://github.com/erf-model/GALE>`__ (wind turbines) and
`FLARE <https://github.com/erf-model/FLARE>`__ (fire and structures) use the
same layout.

==================  ================
Linux CPU           |ci|
GPU (compile)       |gpu|
Style               |style|
Documentation       |docs|
==================  ================

.. |ci| image:: https://github.com/erf-model/VENT/actions/workflows/ci.yml/badge.svg?branch=development
.. |gpu| image:: https://github.com/erf-model/VENT/actions/workflows/gpu.yml/badge.svg?branch=development
.. |style| image:: https://github.com/erf-model/VENT/actions/workflows/style.yml/badge.svg?branch=development
.. |docs| image:: https://github.com/erf-model/VENT/actions/workflows/docs.yml/badge.svg?branch=development

Building and running
--------------------

.. code-block:: bash

   git clone https://github.com/erf-model/VENT.git
   cd VENT
   git submodule update --init
   git -C Submodules/ERF submodule update --init Submodules/AMReX Submodules/googletest
   cmake -S . -B cmake-build -DERF_ENABLE_MPI=ON
   cmake --build cmake-build -j
   cd Exec/Skeleton
   mpiexec -n 2 ../../cmake-build/ERF/Exec/erf_exec inputs_skeleton

Every ERF build option (``ERF_ENABLE_CUDA``, ``ERF_ENABLE_HIP``,
``ERF_ENABLE_SYCL``, ``ERF_ENABLE_FFT``, ...) is given to this configure as it
is given to ERF's. ``Docs/sphinx_doc`` holds the documentation sources.

Layout
------

.. list-table::
   :header-rows: 1
   :widths: 26 74

   * - Folder
     - Contents
   * - ``Coolers/``
     - VENT's structure model ``vent`` and its unit tests.
   * - ``Exec/``
     - Cases, one folder each with a README, and the GNU make driver.
   * - ``Tests/``
     - CTest registration and test drivers.
   * - ``Docs/sphinx_doc/``
     - Documentation sources.
   * - ``Submodules/ERF``
     - ERF, pinned to one commit.

Tests
-----

.. code-block:: bash

   cmake -S . -B cmake-build -DERF_ENABLE_MPI=ON -DERF_ENABLE_TESTS=ON
   cmake --build cmake-build -j
   ctest --test-dir cmake-build/Tests --output-on-failure

License
-------

VENT is distributed under the same license as ERF; see ``LICENSE.md`` and
``copyright.txt``.
