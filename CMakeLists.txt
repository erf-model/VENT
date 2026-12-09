# VENT: data center campus heat rejection for ERF.
#
# ERF is a git submodule (Submodules/ERF). This file adds it with add_subdirectory and
# compiles VENT's model folder, Coolers/, into it as ERF structure model "vent" through
# ERF's structure-model hooks (ERF_STRUCTURE_MODEL_DIRS). The pattern is ERF's own
# parent-project test, Submodules/ERF/Tests/ParentProject, as in GALE.
#
#   git submodule update --init
#   git -C Submodules/ERF submodule update --init Submodules/AMReX Submodules/googletest
#   cmake -S . -B <build dir> -DERF_ENABLE_MPI=ON
#   cmake --build <build dir>
#
# Every ERF option (ERF_ENABLE_MPI, ERF_ENABLE_CUDA, ERF_ENABLE_FFT, ...) is given here as
# it is given to ERF. The executable is <build dir>/ERF/Exec/erf_exec.

# 3.25, as ERF's internal AMReX. (3.21 is the least for the normal variables set below:
# it has policy CMP0126, without which ERF's set(... CACHE ...) drops
# ERF_STRUCTURE_MODEL_DIRS on the first configure.)
cmake_minimum_required(VERSION 3.25)
project(VENT CXX C)

set(VENT_ERF_DIR "${PROJECT_SOURCE_DIR}/Submodules/ERF" CACHE PATH
    "ERF source tree to add with add_subdirectory (default: the Submodules/ERF submodule)")
if(NOT EXISTS "${VENT_ERF_DIR}/CMake/BuildERFExe.cmake")
  message(FATAL_ERROR "VENT_ERF_DIR: ${VENT_ERF_DIR} is not an ERF source tree. "
                      "Run 'git submodule update --init' first.")
endif()
if(NOT EXISTS "${VENT_ERF_DIR}/Source/MovingBodies/Coupling/ERF_StructureModelRegistry.H")
  message(FATAL_ERROR "VENT_ERF_DIR: ${VENT_ERF_DIR} has no structure coupling "
                      "(Source/MovingBodies/Coupling); VENT needs a newer ERF.")
endif()

########################## OPTIONS ##################################

option(ERF_ENABLE_TESTS "Register VENT's regression tests (CTest); ERF's own regression suite is not registered" OFF)
# ERF defaults its unit tests to ERF_ENABLE_TESTS, but ERF is handed ERF_ENABLE_TESTS=OFF below;
# VENT makes the option first, with the same default, so -DERF_ENABLE_TESTS=ON still builds them
option(ERF_ENABLE_UNIT_TESTS "Build ERF's GoogleTest executables with VENT's unit tests in them" ${ERF_ENABLE_TESTS})

########################## VENT MODEL ##############################

# VENT's model (Coolers/, structure model "vent") is registered through ERF's structure
# coupling, which is part of ERF's moving-bodies framework. A configure that turns the
# framework off is stopped: VENT without it would be ERF alone.
if(DEFINED ERF_ENABLE_MOVING_BODIES AND NOT ERF_ENABLE_MOVING_BODIES)
  message(FATAL_ERROR "ERF_ENABLE_MOVING_BODIES=${ERF_ENABLE_MOVING_BODIES}: VENT needs ERF's structure "
                      "coupling. Give -DERF_ENABLE_MOVING_BODIES=ON, or remove the entry with "
                      "-UERF_ENABLE_MOVING_BODIES.")
endif()
option(ERF_ENABLE_MOVING_BODIES "Enable ERF's actuator core and structure coupling and compile in VENT's model (Coolers/, structure model vent)" ON)

# Coolers/ is compiled in whether or not ERF_STRUCTURE_MODEL_DIRS names the directory.
# Relative entries are resolved against ERF's Exec/, as ERF's build_erf_lib does.
set(VENT_COOLERS_DIR "${PROJECT_SOURCE_DIR}/Coolers")
get_filename_component(_vent_real "${VENT_COOLERS_DIR}" REALPATH)
set(_vent_listed OFF)
foreach(_d IN LISTS ERF_STRUCTURE_MODEL_DIRS)
  get_filename_component(_d_real "${_d}" REALPATH BASE_DIR "${VENT_ERF_DIR}/Exec")
  if(_d_real STREQUAL _vent_real)
    set(_vent_listed ON)
  endif()
endforeach()
if(NOT _vent_listed)
  list(APPEND ERF_STRUCTURE_MODEL_DIRS "${VENT_COOLERS_DIR}")
endif()
message(STATUS "Structure model directories: ${ERF_STRUCTURE_MODEL_DIRS}")

########################## ERF ##################################

# ERF_ENABLE_TESTS registers VENT's regression tests (Tests/CMakeLists.txt). ERF's own suite
# stays off: ERF is handed ERF_ENABLE_TESTS=OFF as a normal variable, which its option() keeps
# (policy CMP0077). ERF_ENABLE_UNIT_TESTS, if on, builds ERF's GoogleTest executables with
# VENT's unit tests in them (Coolers/ERFStructureModel.cmake).
set(_vent_tests ${ERF_ENABLE_TESTS})
set(ERF_ENABLE_TESTS OFF)
if(_vent_tests)
  set(ERF_ENABLE_FCOMPARE ON)   # the plotfile comparisons need amrex_fcompare
  # ERF makes its test builds AMReX testing builds (MultiFabs start as signaling NaNs) from
  # ERF_ENABLE_TESTS, which it is handed as OFF here; -DAMReX_TESTING=ON or OFF overrides this
  if(NOT DEFINED AMReX_TESTING)
    set(AMReX_TESTING ON)
  endif()
endif()

if(_vent_tests OR ERF_ENABLE_UNIT_TESTS)
  enable_testing()
endif()
add_subdirectory("${VENT_ERF_DIR}" ERF)
unset(ERF_ENABLE_TESTS)   # back to the cache value

if(_vent_tests OR ERF_ENABLE_UNIT_TESTS)
  add_subdirectory(Tests)
endif()
