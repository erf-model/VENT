VENT
====

**VENT** couples data center cooling equipment to the
`ERF <https://github.com/erf-model/ERF>`__ atmospheric code. Its aim is campus heat rejection:
how much of the heat that a campus's coolers reject returns to their own inlets during a heat
event, and what that does to cooling margin and facility power.

This is the repository skeleton. VENT registers a structure model named ``vent`` with ERF. The
model has no cooler units yet and does not change the flow. Every ERF capability (terrain,
mesh refinement, LES and RANS closures, the surface layer) is available to a VENT run.

.. grid:: 1 2 2 2
   :gutter: 3

   .. grid-item-card:: Getting started
      :link: GettingStarted
      :link-type: doc

      Build VENT and run the skeleton case in a few minutes.

   .. grid-item-card:: Inputs
      :link: Inputs
      :link-type: doc

      How a deck selects the model, and what the model writes to a checkpoint.

   .. grid-item-card:: How the coupling works
      :link: theory/Coupling
      :link-type: doc

      When ERF calls the model, what the skeleton does at each call, and the code layout.

   .. grid-item-card:: Limitations
      :link: Limitations
      :link-type: doc

      What a run requires, what is not supported, and what is not built or tested.

.. rubric:: How VENT relates to ERF

VENT takes ERF as a git submodule (``Submodules/ERF``) and adds the structure model ``vent``
in ``Coolers/``. It builds on ERF's
`structure coupling <https://erf.readthedocs.io/en/latest/theory/StructureCoupling.html>`__
and changes no ERF file. ERF's own inputs and build options are documented in the
`ERF documentation <https://erf.readthedocs.io/en/latest/>`__. These pages cover only what VENT
adds. `GALE <https://erf-model.github.io/GALE/>`__ uses the same layout for wind turbines.

.. toctree::
   :caption: User guide
   :maxdepth: 1
   :hidden:

   GettingStarted
   Building
   Inputs
   Limitations

.. toctree::
   :caption: Theory
   :maxdepth: 2
   :hidden:

   theory/Coupling

.. toctree::
   :caption: Verification
   :maxdepth: 1
   :hidden:

   RegressionTests
