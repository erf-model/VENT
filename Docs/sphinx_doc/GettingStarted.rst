Getting started
===============

This page builds VENT and runs one case. For build options, see :doc:`Building`.

1. Clone
--------

.. code-block:: bash

   git clone https://github.com/erf-model/VENT.git && cd VENT
   git submodule update --init Submodules/ERF
   git -C Submodules/ERF submodule update --init Submodules/AMReX Submodules/googletest

2. Build
--------

.. code-block:: bash

   cmake -S . -B cmake-build -DERF_ENABLE_MPI=ON
   cmake --build cmake-build -j

The executable is ``cmake-build/ERF/Exec/erf_exec``. ERF's
`Getting Started <https://erf.readthedocs.io/en/latest/GettingStarted.html>`__ page lists the
compilers and libraries it needs.

3. Run a case
-------------

Each folder in ``Exec`` is a ready-to-run case with its own README:

.. code-block:: bash

   cp -r Exec/Registration run-registration
   cd run-registration
   mpiexec -n 2 ../cmake-build/ERF/Exec/erf_exec inputs_registration

It takes a few seconds: eight steps of ERF's advecting isentropic vortex with VENT's model
selected.

4. Look at the output
---------------------

==========================================  ===================================================
File                                        Contents
==========================================  ===================================================
standard output                             one line from the model at start-up and one at the
                                            end of the run
``chk00004/vent/Header``,                   the model's checkpoint record
``chk00008/vent/Header``
``plt00008``                                ERF's flow; the model adds nothing to it
==========================================  ===================================================

The two lines are:

.. code-block:: text

   VENT: structure model vent on level 0, 0 cooler units
   VENT: finished at t = 0.0008 after 8 steps of this run

Next steps
----------

- :doc:`Inputs`: how a deck selects the model.
- :doc:`theory/Coupling`: when ERF calls the model.
- :doc:`Limitations`: check these before planning a run.
