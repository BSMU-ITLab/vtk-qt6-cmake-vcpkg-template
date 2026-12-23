cmake_minimum_required(VERSION 3.21)

# Fallback for builds without presets (plain Qt Creator kit): take vcpkg from VCPKG_ROOT.
if(NOT DEFINED CMAKE_TOOLCHAIN_FILE AND DEFINED ENV{VCPKG_ROOT})
  set(CMAKE_TOOLCHAIN_FILE "$ENV{VCPKG_ROOT}/scripts/buildsystems/vcpkg.cmake" CACHE FILEPATH "")
endif()
# One shared dependency tree for all build configurations.
if(NOT DEFINED VCPKG_INSTALLED_DIR)
  set(VCPKG_INSTALLED_DIR "${CMAKE_CURRENT_SOURCE_DIR}/vcpkg_installed" CACHE PATH "")
endif()

project(vtk-qt6-app LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

set(CMAKE_RUNTIME_OUTPUT_DIRECTORY "${CMAKE_BINARY_DIR}/bin")
set(CMAKE_LIBRARY_OUTPUT_DIRECTORY "${CMAKE_BINARY_DIR}/lib")
set(CMAKE_ARCHIVE_OUTPUT_DIRECTORY "${CMAKE_BINARY_DIR}/lib")

find_package(Qt6 REQUIRED COMPONENTS Core Gui Widgets OpenGLWidgets)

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

add_executable(vtk-qt6-app src/main.cpp)

target_link_libraries(vtk-qt6-app PRIVATE
  Qt6::Core
  Qt6::Gui
  Qt6::Widgets
  Qt6::OpenGLWidgets
  ${VTK_LIBRARIES}
)

vtk_module_autoinit(
  TARGETS vtk-qt6-app
  MODULES ${VTK_LIBRARIES}
)

# Junction rather than a copy: all configurations share one runtime-data dir.
file(TO_NATIVE_PATH "${CMAKE_CURRENT_SOURCE_DIR}/runtime-data" RUNTIME_DATA_DIR)
add_custom_command(TARGET vtk-qt6-app POST_BUILD
  COMMAND ${CMAKE_COMMAND}
          "-DLINK=$<TARGET_FILE_DIR:vtk-qt6-app>/runtime-data"
          "-DTARGET=${RUNTIME_DATA_DIR}"
          -P "${CMAKE_CURRENT_SOURCE_DIR}/cmake/MakeJunction.cmake"
)

# vcpkg applocal copies DLLs but not Qt plugins, and windeployqt --debug
# cannot handle vcpkg's split debug/release tree.
add_custom_command(TARGET vtk-qt6-app POST_BUILD
  COMMAND ${CMAKE_COMMAND}
          "-DQT_TREE=${VCPKG_INSTALLED_DIR}/${VCPKG_TARGET_TRIPLET}"
          "-DCONFIG=$<CONFIG>"
          "-DDEST=$<TARGET_FILE_DIR:vtk-qt6-app>"
          -P "${CMAKE_CURRENT_SOURCE_DIR}/cmake/DeployQtPlugins.cmake"
)
