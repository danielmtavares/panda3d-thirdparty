# Apply a unified diff non-interactively and idempotently.
#
# ExternalProject may re-run the patch step on rebuild while the source tree
# still has the patch applied.  Plain `patch` then prompts "Reversed (or
# previously applied) patch detected!  Assume -R?" and hangs the build; with
# -N -t it doesn't prompt but still exits 1, which fails the step.
#
# If the patch reverse dry run applies cleanly, it is already applied and we
# are done. Otherwise apply it forward, and fail the step if that fails.
#
# Usage (cwd must be the package source root):
#   cmake -D PATCH_FILE=/abs/path/to/file.patch -P apply_patch.cmake

if(NOT DEFINED PATCH_FILE)
  message(FATAL_ERROR "apply_patch.cmake requires -D PATCH_FILE=...")
endif()
if(NOT EXISTS "${PATCH_FILE}")
  message(FATAL_ERROR "Patch file does not exist: ${PATCH_FILE}")
endif()

execute_process(
  COMMAND patch -p1 -R -s -f --dry-run -i "${PATCH_FILE}"
  RESULT_VARIABLE _reversed
  OUTPUT_QUIET ERROR_QUIET
)

if(_reversed EQUAL 0)
  message(STATUS "Patch already applied, skipping: ${PATCH_FILE}")
  return()
endif()

execute_process(
  COMMAND patch -p1 -N -t -i "${PATCH_FILE}"
  RESULT_VARIABLE _result
)

if(NOT _result EQUAL 0)
  message(FATAL_ERROR "Failed to apply patch (${_result}): ${PATCH_FILE}")
endif()
