# Stage a distributable release: both exes + windeployqt closure + runtime-data.
# qt.conf must never ship (it points at the developer's tree). vcpkg builds Qt
# relocatable, so Qt6Core.dll already resolves paths relative to itself and
# windeployqt leaves it unchanged. No archiving here: inspect, then zip.
if(NOT CONFIG STREQUAL "Release")
  message(FATAL_ERROR "package is Release-only; build it with the x64-release preset")
endif()

set(STAGING "${SRC_DIR}/dist/${APP_NAME}-${VERSION}")
set(EXE_NAME "${APP_NAME}-${VERSION}")
# Staging is fully regenerated so stale files cannot leak into a package.
file(REMOVE_RECURSE "${STAGING}")
file(MAKE_DIRECTORY "${STAGING}")
file(COPY_FILE "${BIN_DIR}/${EXE_NAME}.exe" "${STAGING}/${EXE_NAME}.exe")

execute_process(
  COMMAND ${CMAKE_COMMAND} -E env "PATH=${QT_TREE}/bin;$ENV{PATH}"
          "${QT_TREE}/tools/Qt6/bin/windeployqt.exe"
          --release --no-translations --no-compiler-runtime
          --no-system-d3d-compiler --no-system-dxc-compiler --no-opengl-sw
          "${STAGING}/${EXE_NAME}.exe"
  RESULT_VARIABLE result
)
if(NOT result EQUAL 0)
  message(FATAL_ERROR "windeployqt failed with result ${result}")
endif()

# Defensive: windeployqt does not remove qt.conf, and a shipped one breaks installs.
if(EXISTS "${STAGING}/qt.conf")
  file(REMOVE "${STAGING}/qt.conf")
endif()

# Console twin for on-site diagnostics; same link closure as the GUI exe,
# so the single windeployqt pass above covers both.
file(COPY_FILE "${BIN_DIR}/${EXE_NAME}-c.exe" "${STAGING}/${EXE_NAME}-c.exe")

file(GLOB payload "${SRC_DIR}/runtime-data/*")
list(LENGTH payload payload_count)
if(payload_count LESS 2)
  message(WARNING "runtime-data has no payload (only README.md or empty); the package will lack data")
endif()
if(EXISTS "${SRC_DIR}/runtime-data")
  file(COPY "${SRC_DIR}/runtime-data/" DESTINATION "${STAGING}/runtime-data")
endif()

message(STATUS "Package staged: ${STAGING} - inspect it, then archive manually")
