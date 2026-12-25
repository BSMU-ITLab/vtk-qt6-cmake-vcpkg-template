# vtk-qt6-cmake-vcpkg-template

Minimal template project: NIfTI volume rendering with **VTK 9.7.2** + **Qt 6.12.1**
(`QVTKOpenGLNativeWidget` inside `QMdiArea`). CMake-only build.

## Layout

```
LICENSE                   # BSD-3-Clause license text
CMakeLists.txt            # project logic
CMakePresets.json         # build recipes: x64-debug, x64-release
vcpkg.json                # dependencies (vcpkg manifest mode)
vcpkg-configuration.json  # overlay ports
vcpkg-ports/              # overlay port: vtk 9.7.2
cmake/                    # POST_BUILD and packaging helper scripts
src/main.cpp
runtime-data/             # runtime payload, not committed (see its README.md)
vcpkg_installed/          # built dependencies (not committed, vcpkg default name)
build/                    # build output, disposable (not committed)
    x64-debug/bin/        # same contents as release, debug binaries
    x64-release/bin/      # exes + DLLs + qt.conf + runtime-data junction
package.cmd               # double-click launcher for the package target
dist/                     # staged release packages (not committed)
    VTK-Qt6-App-1.0.0/    # self-contained, ready to inspect and zip
```

## Prerequisites

1. Visual Studio Build Tools (MSVC x64) - the compiler.
2. CMake >= 3.21 and Ninja (bundled with Build Tools, "C++ CMake tools" component).
3. [vcpkg](https://github.com/microsoft/vcpkg) - the dependency manager:

   ```bat
   git clone https://github.com/microsoft/vcpkg.git C:\vcpkg
   C:\vcpkg\bootstrap-vcpkg.bat
   setx VCPKG_ROOT C:\vcpkg
   ```

   `C:\vcpkg` is an example path, any location works. `setx` stores the variable
   permanently; open a new terminal afterwards so CMake and Qt Creator pick it up.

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

## Run (how the exe finds Qt)

Executables (both in `build/<config>/bin/`): `VTK-Qt6-App-<version>.exe` - GUI
subsystem, no console window; `VTK-Qt6-App-<version>-c.exe` - console subsystem,
the same app with a console showing Qt/VTK warnings. Both share the DLLs, qt.conf
and junction below. The window title shows the app name and version; the version
is also embedded in the exe (Properties -> Details). Name and version have a single
source in `CMakeLists.txt` (`APP_DISPLAY_NAME` and `project(... VERSION ...)`).

- Dependency DLLs are copied next to the exe at build time (vcpkg applocal), plus the
  few DLLs only plugins need (`cmake/DeployQtRuntimeDlls.cmake`).
- Plugins and QML are NOT copied: a generated `bin/qt.conf` points Qt at the shared
  tree, config-aware (debug half for Debug, release half for Release). This keeps QML
  projects cheap (no per-config copy of the big qml tree) but means a build-tree exe
  needs the tree present at run time.
- `runtime-data` next to the exe is a junction to the root `runtime-data/`, created at
  build time. The app looks for data beside the exe, so launches work from Qt Creator,
  from cmd and by double click, without setting a working directory.

For a QML project add `--qmldir <your qml sources>` to the windeployqt call in
`cmake/PackageRelease.cmake` so packages get the minimal QML set; the dev-time qt.conf
already covers QML imports from the tree.

## Package a release for distribution

```bat
cmake --build --preset x64-release --target package
```

Stages a self-contained folder `dist/VTK-Qt6-App-<version>/` (version comes from
`project(... VERSION ...)`): both exes + windeployqt DLL/plugin closure + `runtime-data/`.
`qt.conf` is deliberately absent - a shipped qt.conf would point at the developer's
tree and break the install. vcpkg builds Qt relocatable, so Qt6Core.dll already
resolves paths relative to itself and windeployqt leaves it unchanged.
The staging dir is regenerated on every run; nothing is archived - inspect the folder,
then zip it yourself. In Qt Creator the same is available as the `package` build target;
on Windows you can also double-click `package.cmd` in the repo root - it locates MSVC via
vswhere and runs the same target without a manual developer prompt.
Release-only: the script refuses to run in Debug. The console twin `-c` ships too:
run it on the target machine to see Qt/VTK warnings when something misbehaves.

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

## License

BSD-3-Clause - see [LICENSE](LICENSE). Covers the template code itself;
dependencies (Qt, VTK, ...) keep their own licenses.
