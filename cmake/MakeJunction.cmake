# Junction instead of a symlink: symlinks need admin rights on Windows.
# mklink parses forward slashes as switches, so paths must be native.
file(TO_NATIVE_PATH "${LINK}" LINK)
file(TO_NATIVE_PATH "${TARGET}" TARGET)
if(NOT EXISTS "${LINK}")
  execute_process(
    COMMAND cmd /c mklink /J "${LINK}" "${TARGET}"
    RESULT_VARIABLE result
  )
  if(NOT result EQUAL 0)
    message(FATAL_ERROR "Failed to create junction: ${LINK} -> ${TARGET}")
  endif()
endif()
