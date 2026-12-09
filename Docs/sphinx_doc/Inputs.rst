.. _sec:VentInputs:

Inputs
======

VENT's keys will start with ``vent.``. The skeleton reads none: the only key a deck needs is
ERF's own selector.

General rules:

- ``erf.structures.model = vent`` turns the model on. Without it the model is not created and
  nothing of VENT runs.
- ERF stops the run when ``erf.structures.model`` names a model that is not compiled into the
  executable, and lists the names it accepts.
- Every key VENT adds later will be range-checked at start-up. The run will stop, naming the
  key, when one is out of range or not finite. Each key will be listed here with its values
  and default.
- Run requirements are in :doc:`Limitations`.

Model selection
---------------

.. list-table::
   :header-rows: 1
   :widths: 26 46 14 14
   :class: inputs

   * - Key
     - Description
     - Values
     - Default
   * - ``erf.structures.model``
     - ERF's key that selects the structure model of the run. ``vent`` selects VENT's model.
     - ``vent``
     - not set

.. _sec:VentCheckpoint:

Checkpoint record
-----------------

With the model selected, every ERF checkpoint holds the model's record,
``<checkpoint>/vent/Header``:

.. code-block:: text

   VENT checkpoint
   version 1
   units 0

A restart (``erf.restart``) with the model selected reads this file. The run stops, naming the
file, in the cases below.

.. list-table::
   :header-rows: 1
   :widths: 40 60

   * - Case
     - Message
   * - The checkpoint has no ``vent/Header``
     - ``the checkpoint ... holds no state of this model``
   * - The version is not the one the executable reads
     - ``... has version N; this executable reads version 1``
   * - The number of units differs from the run's
     - ``... holds N cooler units; this run has 0``

A checkpoint written with the model can be restarted without it: ERF does not read the record
then.

.. _sec:Outputs:

Outputs
-------

.. list-table::
   :header-rows: 1
   :widths: 40 60

   * - Output
     - Contents
   * - standard output, at start-up
     - ``VENT: structure model vent on level L, N cooler units``, with the checkpoint's name
       on a restart.
   * - standard output, at the end
     - ``VENT: finished at t = T after N steps of this run``. Steps are counted from the
       start of this run, not from step 0.
   * - ``<checkpoint>/vent/Header``
     - The record above.

The model adds no fields to ERF's plotfiles.
