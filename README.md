# vtk-qt6-cmake-vcpkg-template

Minimal template project: NIfTI volume rendering with **VTK 9.7.2** + **Qt 6.12.1**
(`QVTKOpenGLNativeWidget` inside `QMdiArea`). CMake-only build.

## Layout

```
├── CMakeLists.txt            # project logic
├── CMakePresets.json         # build recipes: x64-debug, x64-release
├── vcpkg.json                # dependencies (vcpkg manifest mode)
├── vcpkg-configuration.json  # overlay ports
├── vcpkg-ports/              # overlay port: vtk 9.7.2
├── cmake/                    # POST_BUILD helper scripts (PascalCase, CMake convention)
├── src/main.cpp
├── runtime-data/             # runtime payload, not committed (see its README.md)
├── vcpkg_installed/          # built dependencies (not committed, vcpkg default name)
└── build/                    # build output, disposable (not committed)
    └── x64-release/bin/      # exe + DLLs + plugins + runtime-data junction
```

## Prerequisites

1. Visual Studio Build Tools (MSVC x64) - the compiler.
2. CMake >= 3.21 and Ninja (bundled with Build Tools, "C++ CMake tools" component).
3. [vcpkg](https://github.com/microsoft/vcpkg): clone it, run `bootstrap-vcpkg.bat`,
   set the `VCPKG_ROOT` environment variable to the clone path (e.g. `C:\vcpkg`).

## Build

From "x64 Native Tools Command Prompt" (or any terminal with the MSVC environment):

```bat
cmake --preset x64-release
cmake --build --preset x64-release
```

For debugging use `x64-debug` the same way. Both configurations share one dependency
tree `vcpkg_installed/` (the `x64-windows` triplet ships release and debug binaries).

The first configure installs dependencies from `vcpkg.json`.
**Note:** building Qt and VTK from scratch takes hours. If you already have a matching
`vcpkg_installed` tree (from a colleague or another project with the same dependencies),
place it in the project root - vcpkg will see everything installed and rebuild nothing.

Versions are pinned: `builtin-baseline` in `vcpkg.json` (registry versions) and the
overlay port `vcpkg-ports/vtk` (VTK 9.7.2 with `qt` and `dicom` features).

## Runtime data

`runtime-data/` holds files the app reads at run time; its contents are gitignored
(size and privacy), only its README.md is committed. After cloning, place a NIfTI
volume there named `sample-volume.nii.gz` (any public sample or your own scan).
Without it the project still builds and runs, but the viewer shows an empty scene.

## Run

Executable: `build/<config>/bin/vtk-qt6-app.exe`.

- Dependency DLLs are copied next to the exe at build time (vcpkg applocal).
- Qt plugins are deployed next to the exe at build time (POST_BUILD,
  `cmake/DeployQtPlugins.cmake`); only changed files are copied. windeployqt is not
  needed (its `--debug` mode is incompatible with the vcpkg layout).
- `runtime-data` next to the exe is a junction to the root `runtime-data/`, created at
  build time. The app looks for data beside the exe, so launches work from Qt Creator,
  from cmd and by double click, without setting a working directory.

## Qt Creator

Open `CMakeLists.txt` as a project. Qt Creator 21 cannot create kits from these presets
on MSVC (its probe configure runs without the MSVC environment), so preset errors in
Issues are harmless noise. Use a manual MSVC x64 kit instead: on Configure Project
select it, enable Debug and Release, and set the build directories to `build/x64-debug`
and `build/x64-release`. Leave the kit's Qt version empty: Qt comes from vcpkg, and a
registered Qt version would leak its paths into every project. `CMakeLists.txt` has
fallbacks (via `VCPKG_ROOT`), so kit builds configure without presets. The presets
remain the source of truth for command-line builds and other IDEs.

To debug inside Creator, install "Debugging Tools for Windows" (Windows SDK component)
and point the kit's Debugger at `cdb.exe`.
