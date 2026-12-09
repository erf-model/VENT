# GNU make for VENT: ERF (Submodules/ERF) with VENT's model (structure model "vent",
# ../Coolers) compiled in. Run "make" in this folder; the executable and tmp_build_dir are
# written here, not into the submodule. CMake (the top-level CMakeLists.txt) is the tested build.

# AMReX
COMP      = gnu
PRECISION = DOUBLE

# Performance
USE_MPI  = TRUE
USE_OMP  = FALSE
USE_CUDA = FALSE
USE_HIP  = FALSE
USE_SYCL = FALSE

DEBUG         = FALSE
TEST          = TRUE
USE_ASSERTION = TRUE

# VENT's model registers through ERF's structure coupling
USE_MOVING_BODIES = TRUE

VENT_HOME      := $(abspath ..)
ERF_HOME       := $(VENT_HOME)/Submodules/ERF
STRUCTURE_HOME := $(VENT_HOME)/Coolers

ifeq ($(wildcard $(ERF_HOME)/Exec/Make.ERF),)
    $(error $(ERF_HOME) has no Exec/Make.ERF; run 'git submodule update --init' first)
endif

# ERF's general problem setup, as ERF's own Exec/GNUmakefile uses
ERF_PROBLEM_DIR = $(ERF_HOME)/Exec
include $(ERF_HOME)/Exec/Make.ERF
