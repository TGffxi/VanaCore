@echo off
setlocal
cd /d "%~dp0..\.."
set "LUAJIT=build\obj\luajit\Release"
if not exist "%LUAJIT%\lua51.lib" exit /b 1
set "VSWHERE=%ProgramFiles(x86)%\Microsoft Visual Studio\Installer\vswhere.exe"
for /f "usebackq delims=" %%i in (`"%VSWHERE%" -latest -products * -requires Microsoft.VisualStudio.Component.VC.Tools.x86.x64 -property installationPath`) do set "VSDIR=%%i"
if not defined VSDIR exit /b 1
call "%VSDIR%\VC\Auxiliary\Build\vcvars32.bat" >nul
if errorlevel 1 exit /b 1
cl /nologo /MT /O1 /I "%LUAJIT%\src" tools\luatest\compat_luarun.c "%LUAJIT%\lua51.lib" /Fo:build\obj\compat_luarun.obj /Fe:build\obj\compat_luarun.exe
if errorlevel 1 exit /b 1
build\obj\compat_luarun.exe tools\luatest\compat_delivery_test.lua src\core\lua\compat\windower.lua
if errorlevel 1 exit /b 1
build\obj\compat_luarun.exe tools\luatest\pack_test.lua src\core\lua\compat\windower.lua
exit /b %errorlevel%
