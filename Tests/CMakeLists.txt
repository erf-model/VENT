# VENT's tests. ERF's own regression suite is not registered (the top-level CMakeLists.txt hands
# ERF ERF_ENABLE_TESTS=OFF). VENT's regression tests are registered here with ERF_ENABLE_TESTS;
# VENT's unit tests are built into ERF's GoogleTest executable with ERF_ENABLE_UNIT_TESTS
# (Coolers/ERFStructureModel.cmake) and registered by ERF with its own.

if(_vent_tests)
  if(NOT TARGET fcompare)
    message(FATAL_ERROR "VENT's tests need the AMReX tool fcompare, which ERF builds only with "
                        "its internal AMReX (ERF_USE_INTERNAL_AMREX=ON)")
  endif()
  find_program(VENT_TEST_BASH bash REQUIRED)

  if(NOT DEFINED ERF_TEST_NRANKS OR "${ERF_TEST_NRANKS}" STREQUAL "")
    set(ERF_TEST_NRANKS 2 CACHE STRING "Number of MPI ranks to use for each regression test" FORCE)
  endif()
  if(NOT ERF_TEST_NRANKS MATCHES "^[1-9][0-9]*$")
    message(FATAL_ERROR "ERF_TEST_NRANKS must be a positive whole number, not '${ERF_TEST_NRANKS}'")
  endif()

  # The command that runs erf_exec on n ranks; the bare executable without MPI. The launcher
  # variables may hold several words ("flux run", "--oversubscribe --allow-run-as-root"), which
  # are split here as ERF's Tests/Unit/CMakeLists.txt splits them.
  if(ERF_ENABLE_MPI)
    if(NOT MPIEXEC_EXECUTABLE)   # empty, or MPIEXEC_EXECUTABLE-NOTFOUND from FindMPI
      message(FATAL_ERROR "VENT's tests need an MPI launcher: set MPIEXEC_EXECUTABLE "
                          "(and MPIEXEC_NUMPROC_FLAG) for this system")
    endif()
    separate_arguments(_vent_mpiexec UNIX_COMMAND "${MPIEXEC_EXECUTABLE}")
    separate_arguments(_vent_numproc UNIX_COMMAND "${MPIEXEC_NUMPROC_FLAG}")
    separate_arguments(_vent_preflags UNIX_COMMAND "${MPIEXEC_PREFLAGS}")
  endif()
  function(vent_launch out nranks)
    if(ERF_ENABLE_MPI)
      set(${out} ${_vent_mpiexec} ${_vent_numproc} ${nranks} ${_vent_preflags}
                 $<TARGET_FILE:erf_exec> PARENT_SCOPE)
    else()
      set(${out} $<TARGET_FILE:erf_exec> PARENT_SCOPE)
    endif()
  endfunction()
  vent_launch(_vent_run ${ERF_TEST_NRANKS})
  # With MPI the restart runs on one rank more than wrote the checkpoint, so the record is read
  # on another rank count and by ranks that do not do the I/O. A build without MPI has one
  # rank for both.
  math(EXPR _vent_restart_nranks "${ERF_TEST_NRANKS} + 1")
  vent_launch(_vent_run_restart ${_vent_restart_nranks})
  if(NOT ERF_ENABLE_MPI)
    set(_vent_restart_nranks 1)
    message(STATUS "VENT tests: no MPI, so VENT_Registration_RestartParity restarts on "
                   "the same single rank")
  endif()

  # Exec/Registration (see its README.md). The flow needs no precision-specific gold: each
  # comparison is between two runs of this executable.
  set(_vent_reg_dir "${CMAKE_CURRENT_BINARY_DIR}/Registration")
  file(MAKE_DIRECTORY "${_vent_reg_dir}")
  set(_vent_reg ${VENT_TEST_BASH} "${PROJECT_SOURCE_DIR}/Exec/Registration/registration_test.sh")
  set(_vent_reg_args "${PROJECT_SOURCE_DIR}/Exec/Registration/inputs_registration"
                     $<TARGET_FILE:fcompare> --)

  # Motivation: the model must be compiled in under the name the deck selects, be called at
  # start-up, every step and at the end, and write its record into every checkpoint.
  add_test(NAME VENT_Registration_Run
           COMMAND ${_vent_reg} run ${_vent_reg_args} ${_vent_run}
           WORKING_DIRECTORY "${_vent_reg_dir}")
  set_tests_properties(VENT_Registration_Run PROPERTIES FIXTURES_SETUP VentRegistrationRun)

  # Motivation: a model without cooler units must leave the flow as it is without the model,
  # and a run without the model must restart from a checkpoint written with it.
  add_test(NAME VENT_Registration_NoEffect
           COMMAND ${_vent_reg} no_effect ${_vent_reg_args} ${_vent_run}
           WORKING_DIRECTORY "${_vent_reg_dir}")

  # Motivation: a restart must find the model's record, on any rank count, and continue to
  # the plotfile of the uninterrupted run.
  add_test(NAME VENT_Registration_RestartParity
           COMMAND ${_vent_reg} restart_parity ${_vent_reg_args} ${_vent_run_restart}
           WORKING_DIRECTORY "${_vent_reg_dir}")

  # Motivation: a checkpoint without the model's record, or with a record this executable
  # does not read (another version, another number of units, not a record), must stop
  # the restart and name the file.
  add_test(NAME VENT_Registration_RestartAbort
           COMMAND ${_vent_reg} restart_abort ${_vent_reg_args} ${_vent_run}
           WORKING_DIRECTORY "${_vent_reg_dir}")

  set_tests_properties(VENT_Registration_NoEffect VENT_Registration_RestartParity
                       VENT_Registration_RestartAbort
                       PROPERTIES FIXTURES_REQUIRED VentRegistrationRun)
  set_tests_properties(VENT_Registration_Run VENT_Registration_NoEffect
                       VENT_Registration_RestartParity VENT_Registration_RestartAbort
                       PROPERTIES TIMEOUT 600 LABELS "vent;regression")
  if(ERF_ENABLE_MPI)
    # so that "ctest -j" counts the ranks each test uses
    set_tests_properties(VENT_Registration_Run VENT_Registration_NoEffect
                         VENT_Registration_RestartAbort
                         PROPERTIES PROCESSORS ${ERF_TEST_NRANKS})
    set_tests_properties(VENT_Registration_RestartParity
                         PROPERTIES PROCESSORS ${_vent_restart_nranks})
  endif()

  # As ERF's Tests/CMakeLists.txt does for its own suite: one TMPDIR per test.
  # Open MPI 4 keeps one session directory per user under TMPDIR; concurrent mpiexec
  # launches race on it. Open MPI 5 makes the directory unique per launch itself.
  if(ERF_ENABLE_MPI)
    get_property(_vent_reg_tests DIRECTORY PROPERTY TESTS)
    foreach(_vent_test IN LISTS _vent_reg_tests)
      file(MAKE_DIRECTORY "${CMAKE_CURRENT_BINARY_DIR}/tmp/${_vent_test}")
      set_property(TEST ${_vent_test} APPEND PROPERTY ENVIRONMENT
        "TMPDIR=${CMAKE_CURRENT_BINARY_DIR}/tmp/${_vent_test}")
    endforeach()
  endif()
endif()
