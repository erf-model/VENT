# CMake: VENT's model, compiled into ERF as structure model "vent". ERF includes this file for
# each directory listed in ERF_STRUCTURE_MODEL_DIRS and calls erf_structure_model_add with ERF's
# OBJECT library; ERF_STRUCTURE_MODEL_DIR holds this directory during the call. ERF's Tests/Unit
# includes the file a second time for erf_structure_model_add_unit_tests, so it holds
# definitions only.
function(erf_structure_model_add target)
  set(_dir ${ERF_STRUCTURE_MODEL_DIR})
  target_sources(${target} PRIVATE
    ${_dir}/VENT_Model.cpp
  )
  # public: the unit tests include the model's headers
  target_include_directories(${target} PUBLIC $<BUILD_INTERFACE:${_dir}>)
endfunction()

# The model's GoogleTest files, built into ERF's unit-test executable (erf_unit_tests).
function(erf_structure_model_add_unit_tests target)
  set(_dir ${ERF_STRUCTURE_MODEL_DIR}/Tests/Unit)
  # Motivation: the executable must hold a model registered as "vent" that supports restart,
  # claims no support and adds nothing to the momentum sources ERF hands it.
  target_sources(${target} PRIVATE
    ${_dir}/VENT_GTestModel.cpp
  )
endfunction()
