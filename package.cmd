@echo off
setlocal EnableExtensions
rem Stage the release package (dist/<name>-<version>) without a manual MSVC prompt.
rem vswhere needs -products * to see Build Tools, not only full Visual Studio.

set "VSWHERE=%ProgramFiles(x86)%\Microsoft Visual Studio\Installer\vswhere.exe"
if not exist "%VSWHERE%" (
    echo vswhere not found: install Visual Studio or Build Tools with the C++ workload.
    goto :fail
)

set "VS_PATH="
for /f "usebackq delims=" %%i in (`"%VSWHERE%" -latest -products * -property installationPath`) do set "VS_PATH=%%i"
if not defined VS_PATH (
    echo No Visual Studio / Build Tools instance found by vswhere.
    goto :fail
)

call "%VS_PATH%\VC\Auxiliary\Build\vcvarsall.bat" x64
rem Run from the repo root so --preset resolves CMakePresets.json regardless of caller cwd.
cd /d "%~dp0"
cmake --build --preset x64-release --target package
if errorlevel 1 goto :fail

echo.
echo Package staged under dist\. Inspect it, then archive manually.
goto :end

:fail
echo.
echo Packaging failed.

:end
endlocal
rem Keep the window open on double-click so the result is visible; remove for non-interactive use.
pause
