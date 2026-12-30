@echo off
rem Installs everything blood-stt needs, builds stt.exe and downloads the model.
rem Usage: install.cmd [tiny^|base^|small] [nomodel]
setlocal
cd /d "%~dp0"
set "MODEL=tiny"
set "GET_MODEL=1"
for %%a in (%*) do (
  if /i "%%a"=="nomodel" (set "GET_MODEL=") else set "MODEL=%%a"
)
set "BLOOD_VERSION_PIN=0.0.26"
set "BLOOD=%LOCALAPPDATA%\Programs\Blood\bin\blood.exe"

echo [1/5] Clang (LLVM)
where clang >nul 2>nul && goto have_clang
if exist "%ProgramFiles%\LLVM\bin\clang.exe" goto have_clang
winget install -e --id LLVM.LLVM --accept-package-agreements --accept-source-agreements || goto fail
:have_clang

echo [2/5] Visual Studio Build Tools (C++)
set "VSWHERE=%ProgramFiles(x86)%\Microsoft Visual Studio\Installer\vswhere.exe"
set "VSPATH="
if exist "%VSWHERE%" for /f "usebackq delims=" %%p in (`"%VSWHERE%" -latest -products * -requires Microsoft.VisualStudio.Component.VC.Tools.x86.x64 -property installationPath`) do set "VSPATH=%%p"
if defined VSPATH goto have_vs
winget install -e --id Microsoft.VisualStudio.2022.BuildTools --accept-package-agreements --accept-source-agreements --override "--wait --passive --add Microsoft.VisualStudio.Workload.VCTools --includeRecommended" || goto fail
:have_vs

echo [3/5] Blood %BLOOD_VERSION_PIN%
if exist "%BLOOD%" "%BLOOD%" --version 2>nul | findstr /c:"%BLOOD_VERSION_PIN%" >nul && goto have_blood
curl.exe -fsSL -o "%TEMP%\blood-install.ps1" https://raw.githubusercontent.com/anomalyco/blood/v%BLOOD_VERSION_PIN%/tools/install/install.ps1 || goto fail
powershell -NoProfile -ExecutionPolicy Bypass -File "%TEMP%\blood-install.ps1" -Version %BLOOD_VERSION_PIN% || goto fail
:have_blood

echo [4/5] Build stt.exe
"%BLOOD%" pkg fetch || goto fail
"%BLOOD%" build -o stt.exe || goto fail

echo [5/5] Model ggml-%MODEL%.bin
if not defined GET_MODEL goto done
if exist "ggml-%MODEL%.bin" goto done
curl.exe -fL -o "ggml-%MODEL%.bin.part" https://huggingface.co/ggerganov/whisper.cpp/resolve/main/ggml-%MODEL%.bin || goto fail
move /y "ggml-%MODEL%.bin.part" "ggml-%MODEL%.bin" >nul || goto fail

:done
echo.
echo Done. Try: stt.exe ggml-%MODEL%.bin rekaman.wav --lang id
exit /b 0

:fail
echo.
echo Installation failed at the step above.
exit /b 1
