cmake_minimum_required(VERSION 3.21...3.30)

# Fallback for builds without presets (plain Qt Creator kit): take vcpkg from VCPKG_ROOT.
if(NOT DEFINED CMAKE_TOOLCHAIN_FILE AND DEFINED ENV{VCPKG_ROOT})
  set(CMAKE_TOOLCHAIN_FILE "$ENV{VCPKG_ROOT}/scripts/buildsystems/vcpkg.cmake" CACHE FILEPATH "")
endif()
# One shared dependency tree for all build configurations.
if(NOT DEFINED VCPKG_INSTALLED_DIR)
  set(VCPKG_INSTALLED_DIR "${CMAKE_CURRENT_SOURCE_DIR}/vcpkg_installed" CACHE PATH "")
endif()

project(vtk-qt6-app VERSION 1.0.0 LANGUAGES CXX)

# User-visible name lives here only; the exe name derives from it (spaces -> hyphens)
# and the version comes from project() above. Nothing else hardcodes either.
set(APP_DISPLAY_NAME "VTK Qt6 App")
string(REPLACE " " "-" APP_EXE_NAME "${APP_DISPLAY_NAME}")

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS OFF)

set(CMAKE_RUNTIME_OUTPUT_DIRECTORY "${CMAKE_BINARY_DIR}/bin")
set(CMAKE_LIBRARY_OUTPUT_DIRECTORY "${CMAKE_BINARY_DIR}/lib")
set(CMAKE_ARCHIVE_OUTPUT_DIRECTORY "${CMAKE_BINARY_DIR}/lib")

find_package(Qt6 REQUIRED COMPONENTS Core Gui Widgets OpenGLWidgets)

# Q_OBJECT classes added on top of the template need moc; without AUTOMOC
# they fail to link (missing meta-object symbols).
qt_standard_project_setup()
# Qt 6.12's setup enables only AUTOMOC/AUTOUIC; .qrc resources need AUTORCC.
set(CMAKE_AUTORCC ON)

find_package(VTK REQUIRED COMPONENTS
  CommonCore
  CommonDataModel
  GUISupportQt
  IOImage
  InteractionStyle
  RenderingCore
  RenderingOpenGL2
  RenderingVolume
  RenderingVolumeOpenGL2
)

# Version resource: Explorer Properties shows the version even if the file is renamed.
configure_file(src/app.rc.in "${CMAKE_CURRENT_BINARY_DIR}/app.rc" @ONLY)

add_executable(vtk-qt6-app src/main.cpp "${CMAKE_CURRENT_BINARY_DIR}/app.rc")
# GUI subsystem: no console window beside the app; the -c twin shows warnings.
set_target_properties(vtk-qt6-app PROPERTIES
  WIN32_EXECUTABLE TRUE
  OUTPUT_NAME "${APP_EXE_NAME}-${PROJECT_VERSION}"
)
target_compile_definitions(vtk-qt6-app PRIVATE
  APP_DISPLAY_NAME="${APP_DISPLAY_NAME}"
  APP_VERSION="${PROJECT_VERSION}"
)

target_link_libraries(vtk-qt6-app PRIVATE
  Qt6::Core
  Qt6::Gui
  Qt6::Widgets
  Qt6::OpenGLWidgets
  ${VTK_LIBRARIES}
)

# Console twin: same sources, console subsystem, so Qt/VTK warnings are visible.
# Shares bin/ with the GUI exe and reuses its deployed DLLs, qt.conf and junction.
add_executable(vtk-qt6-app-c src/main.cpp "${CMAKE_CURRENT_BINARY_DIR}/app.rc")
set_target_properties(vtk-qt6-app-c PROPERTIES
  OUTPUT_NAME "${APP_EXE_NAME}-${PROJECT_VERSION}-c"
)
target_compile_definitions(vtk-qt6-app-c PRIVATE
  APP_DISPLAY_NAME="${APP_DISPLAY_NAME}"
  APP_VERSION="${PROJECT_VERSION}"
)
target_link_libraries(vtk-qt6-app-c PRIVATE
  Qt6::Core
  Qt6::Gui
  Qt6::Widgets
  Qt6::OpenGLWidgets
  ${VTK_LIBRARIES}
)
# Building only -c must still run the GUI target's POST_BUILD deploy steps.
add_dependencies(vtk-qt6-app-c vtk-qt6-app)

# Strict MSVC hygiene for our own code: /W4 warnings + /permissive- conformance.
# Qt/VTK headers arrive via <> and are marked external so /W4 stays quiet on them.
if(MSVC)
  target_compile_options(vtk-qt6-app PRIVATE
    /W4 /permissive- /external:anglebrackets /external:W0
  )
  target_compile_options(vtk-qt6-app-c PRIVATE
    /W4 /permissive- /external:anglebrackets /external:W0
  )
endif()

vtk_module_autoinit(
  TARGETS vtk-qt6-app vtk-qt6-app-c
  MODULES ${VTK_LIBRARIES}
)

set(QT_TREE "${VCPKG_INSTALLED_DIR}/${VCPKG_TARGET_TRIPLET}")

# Plugins and QML load from the shared tree; the debug and release halves differ,
# so these paths must follow the build configuration.
file(GENERATE OUTPUT "${CMAKE_RUNTIME_OUTPUT_DIRECTORY}/qt.conf" CONTENT
"[Paths]
Prefix=${QT_TREE}
Plugins=$<IF:$<CONFIG:Debug>,debug/Qt6/plugins,Qt6/plugins>
Qml2Imports=$<IF:$<CONFIG:Debug>,debug/Qt6/qml,Qt6/qml>
")

# Junction rather than a copy: all configurations share one runtime-data dir.
file(TO_NATIVE_PATH "${CMAKE_CURRENT_SOURCE_DIR}/runtime-data" RUNTIME_DATA_DIR)
add_custom_command(TARGET vtk-qt6-app POST_BUILD
  COMMAND ${CMAKE_COMMAND}
          "-DLINK=$<TARGET_FILE_DIR:vtk-qt6-app>/runtime-data"
          "-DTARGET=${RUNTIME_DATA_DIR}"
          -P "${CMAKE_CURRENT_SOURCE_DIR}/cmake/MakeJunction.cmake"
)

# DLL deps of tree-loaded plugins are resolved by the Windows loader, not by Qt,
# so they must sit next to the exe; applocal misses them (the exe does not link them).
add_custom_command(TARGET vtk-qt6-app POST_BUILD
  COMMAND ${CMAKE_COMMAND}
          "-DQT_TREE=${QT_TREE}"
          "-DCONFIG=$<CONFIG>"
          "-DDEST=$<TARGET_FILE_DIR:vtk-qt6-app>"
          -P "${CMAKE_CURRENT_SOURCE_DIR}/cmake/DeployQtRuntimeDlls.cmake"
)

# Release-only staging for distribution: dist/<name>-<version>, never ships qt.conf.
# APP_NAME is the exe base name (not the CMake project name); the script appends the version.
add_custom_target(package
  COMMAND ${CMAKE_COMMAND}
          "-DSRC_DIR=${CMAKE_CURRENT_SOURCE_DIR}"
          "-DBIN_DIR=${CMAKE_RUNTIME_OUTPUT_DIRECTORY}"
          "-DQT_TREE=${QT_TREE}"
          "-DAPP_NAME=${APP_EXE_NAME}"
          "-DVERSION=${PROJECT_VERSION}"
          "-DCONFIG=$<CONFIG>"
          -P "${CMAKE_CURRENT_SOURCE_DIR}/cmake/PackageRelease.cmake"
  DEPENDS vtk-qt6-app
  COMMENT "Staging release package in dist/${APP_EXE_NAME}-${PROJECT_VERSION}"
)
