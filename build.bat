@echo off
REM ============================================================
REM SendProxy Manager - Windows build (x86 + x64, css/dods/hl2dm)
REM
REM Requirements: Visual Studio 2019/2022/2026 (C++), Python 3, AMBuild,
REM and source checkouts of SourceMod and the three hl2sdk branches.
REM Metamod:Source is optional (the extension is a plain SourceMod extension).
REM Paths can be supplied via SM_PATH, MMS_PATH and HL2_ROOT, or placed
REM under deps\, in the repo root, or in ..\
REM
REM Usage: build.bat [--no-zip]
REM ============================================================

setlocal EnableDelayedExpansion
echo [START] SendProxy Windows Build

set SCRIPT_DIR=%~dp0
if "%SCRIPT_DIR:~-1%"=="\" set "SCRIPT_DIR=%SCRIPT_DIR:~0,-1%"

set DO_ZIP=1
if /I "%~1"=="--no-zip" set DO_ZIP=0
if not defined SENDPROXY_SDKS set "SENDPROXY_SDKS=css,dods,hl2dm"

REM ---------- dependencies ----------
if not defined SM_PATH if exist "%SCRIPT_DIR%\deps\sourcemod\public\smsdk_ext.h" set "SM_PATH=%SCRIPT_DIR%\deps\sourcemod"
if not defined SM_PATH if exist "%SCRIPT_DIR%\sourcemod\public\smsdk_ext.h" set "SM_PATH=%SCRIPT_DIR%\sourcemod"
if not defined SM_PATH if exist "%SCRIPT_DIR%\..\sourcemod\public\smsdk_ext.h" set "SM_PATH=%SCRIPT_DIR%\..\sourcemod"

if not defined MMS_PATH if exist "%SCRIPT_DIR%\deps\mmsource\core\metamod_plugins.cpp" set "MMS_PATH=%SCRIPT_DIR%\deps\mmsource"
if not defined MMS_PATH if exist "%SCRIPT_DIR%\mmsource\core\metamod_plugins.cpp" set "MMS_PATH=%SCRIPT_DIR%\mmsource"
if not defined MMS_PATH if exist "%SCRIPT_DIR%\..\mmsource\core\metamod_plugins.cpp" set "MMS_PATH=%SCRIPT_DIR%\..\mmsource"

if not defined HL2_ROOT if exist "%SCRIPT_DIR%\deps\hl2sdk-css\public" set "HL2_ROOT=%SCRIPT_DIR%\deps"
if not defined HL2_ROOT if exist "%SCRIPT_DIR%\hl2sdk-css\public" set "HL2_ROOT=%SCRIPT_DIR%"
if not defined HL2_ROOT if exist "%SCRIPT_DIR%\..\hl2sdk-css\public" set "HL2_ROOT=%SCRIPT_DIR%\.."

echo   SourceMod : %SM_PATH%
if defined MMS_PATH (echo   Metamod   : %MMS_PATH%) else (echo   Metamod   : not found ^(optional^))
echo   HL2SDK    : %HL2_ROOT%
echo   SDKs      : %SENDPROXY_SDKS%
echo.

if not defined SM_PATH goto :error
if not defined HL2_ROOT goto :error

REM ---------- vcvarsall ----------
set "VCBAT="
for %%P in (
  "C:\Program Files\Microsoft Visual Studio\2022\Community\VC\Auxiliary\Build\vcvarsall.bat"
  "C:\Program Files\Microsoft Visual Studio\2022\Professional\VC\Auxiliary\Build\vcvarsall.bat"
  "C:\Program Files\Microsoft Visual Studio\2022\Enterprise\VC\Auxiliary\Build\vcvarsall.bat"
  "C:\Program Files (x86)\Microsoft Visual Studio\2022\BuildTools\VC\Auxiliary\Build\vcvarsall.bat"
  "C:\Program Files (x86)\Microsoft Visual Studio\2022\Community\VC\Auxiliary\Build\vcvarsall.bat"
  "C:\Program Files\Microsoft Visual Studio\18\Community\VC\Auxiliary\Build\vcvarsall.bat"
  "C:\Program Files\Microsoft Visual Studio\18\Professional\VC\Auxiliary\Build\vcvarsall.bat"
  "C:\Program Files\Microsoft Visual Studio\18\Enterprise\VC\Auxiliary\Build\vcvarsall.bat"
  "C:\Program Files (x86)\Microsoft Visual Studio\18\BuildTools\VC\Auxiliary\Build\vcvarsall.bat"
  "C:\Program Files\Microsoft Visual Studio\2019\Community\VC\Auxiliary\Build\vcvarsall.bat"
  "C:\Program Files (x86)\Microsoft Visual Studio\2019\BuildTools\VC\Auxiliary\Build\vcvarsall.bat"
) do (
  if exist %%P if not defined VCBAT set "VCBAT=%%~P"
)
if not defined VCBAT (
  echo [ERROR] vcvarsall.bat not found.
  goto :error
)

python --version 2>&1
if errorlevel 1 ( echo [ERROR] Python not found. & goto :error )
python -c "from ambuild2 import run" >nul 2>&1
if errorlevel 1 (
  python -m pip install --upgrade pip setuptools wheel
  python -m pip install --upgrade git+https://github.com/alliedmodders/ambuild || goto :error
)

REM ---------- build both architectures ----------
call :build_one x86 x86 || goto :error
call :build_one x64 x64 || goto :error

REM ---------- stage dist ----------
echo.
echo [STAGE] Assembling release folder...
set "DIST=%SCRIPT_DIR%\dist"
if exist "%DIST%" rmdir /s /q "%DIST%"
mkdir "%DIST%\addons\sourcemod\extensions\x64" 2>nul
mkdir "%DIST%\addons\sourcemod\scripting\include" 2>nul
mkdir "%DIST%\addons\sourcemod\gamedata" 2>nul

for %%G in (css dods hl2dm) do (
  if exist "%SCRIPT_DIR%\build_x86\package\addons\sourcemod\extensions\sendproxy.ext.2.%%G.dll" (
    copy /Y "%SCRIPT_DIR%\build_x86\package\addons\sourcemod\extensions\sendproxy.ext.2.%%G.dll" "%DIST%\addons\sourcemod\extensions\" >nul
  ) else (
    echo [ERROR] 32-bit binary for %%G missing.
    goto :error
  )
  if exist "%SCRIPT_DIR%\build_x64\package\addons\sourcemod\extensions\x64\sendproxy.ext.2.%%G.dll" (
    copy /Y "%SCRIPT_DIR%\build_x64\package\addons\sourcemod\extensions\x64\sendproxy.ext.2.%%G.dll" "%DIST%\addons\sourcemod\extensions\x64\" >nul
  ) else (
    echo [ERROR] 64-bit binary for %%G missing.
    goto :error
  )
)

if exist "%SCRIPT_DIR%\addons\sourcemod\scripting\include\sendproxy.inc" copy /Y "%SCRIPT_DIR%\addons\sourcemod\scripting\include\sendproxy.inc" "%DIST%\addons\sourcemod\scripting\include\" >nul
copy /Y NUL "%DIST%\addons\sourcemod\extensions\sendproxy.autoload" >nul
if exist "%SCRIPT_DIR%\gamedata\sendproxy.txt" copy /Y "%SCRIPT_DIR%\gamedata\sendproxy.txt" "%DIST%\addons\sourcemod\gamedata\" >nul

REM ---------- version ----------
REM Extract SMEXT_CONF_VERSION from the extension config. The default
REM delimiters of "for /f" are space and tab, so the third token is the
REM quoted version string.
set "VERSION=1.3.0"
for /f "tokens=3" %%V in ('findstr /R /C:"SMEXT_CONF_VERSION" "%SCRIPT_DIR%\extension\sdk\smsdk_config.h"') do (
  if not "%%~V"=="" set "VERSION=%%~V"
)

if "%DO_ZIP%"=="1" (
  powershell -NoProfile -Command "Compress-Archive -Path '%DIST%\*' -DestinationPath '%SCRIPT_DIR%\SendProxy-%VERSION%-all-windows.zip' -Force"
)

echo [OK] Built version %VERSION%
echo   dist\ -^> %DIST%
exit /b 0

:build_one
set "ARCH=%1"
set "VCVARS=%2"
echo ----------------------------------------
echo   Building for %ARCH%
echo ----------------------------------------
if exist "%SCRIPT_DIR%\build_%ARCH%" rmdir /s /q "%SCRIPT_DIR%\build_%ARCH%"
mkdir "%SCRIPT_DIR%\build_%ARCH%"
call "%VCBAT%" %VCVARS%
if errorlevel 1 exit /b 1
cd /d "%SCRIPT_DIR%\build_%ARCH%"
REM Metamod:Source is optional (the extension is a plain SourceMod extension).
if defined MMS_PATH (
  python "%SCRIPT_DIR%\extension\configure.py" --sm-path "%SM_PATH%" --mms-path "%MMS_PATH%" --hl2sdk-root "%HL2_ROOT%" --sdks=%SENDPROXY_SDKS% --enable-optimize --arch=%ARCH%
) else (
  python "%SCRIPT_DIR%\extension\configure.py" --sm-path "%SM_PATH%" --hl2sdk-root "%HL2_ROOT%" --sdks=%SENDPROXY_SDKS% --enable-optimize --arch=%ARCH%
)
if errorlevel 1 exit /b 1
ambuild
if errorlevel 1 exit /b 1
cd /d "%SCRIPT_DIR%"
echo   [OK] %ARCH% complete.
exit /b 0

:error
echo [BUILD FAILED]
endlocal
exit /b 1
