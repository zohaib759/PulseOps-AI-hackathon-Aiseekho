@echo off
setlocal EnableDelayedExpansion
cd /d "%~dp0..\backend"

set MODE=%~1
if /i "%MODE%"=="setup" goto :setup
if /i "%MODE%"=="install" goto :setup

REM ---------- Normal start (deps already installed) ----------
if not exist "venv\Scripts\python.exe" (
  echo Virtual environment not found. Running first-time setup...
  goto :setup
)

call venv\Scripts\activate.bat
python -c "import fastapi, uvicorn" 2>nul || (
  echo Dependencies missing. Running pip install...
  goto :install_deps
)

echo.
echo  PulseOps AI Backend
echo  -------------------
python --version
echo  API:  http://127.0.0.1:8000
echo  Docs: http://127.0.0.1:8000/docs
echo.
python -m uvicorn main:app --reload --host 0.0.0.0 --port 8000
pause
exit /b 0

REM ---------- First-time / repair: run_backend.bat setup ----------
:setup
echo PulseOps AI — backend setup
echo.

call :find_stable_python
if errorlevel 1 exit /b 1

if exist "venv\Scripts\python.exe" (
  for /f "delims=" %%i in ('venv\Scripts\python.exe -c "import sys; print(sys.version)"') do set VENVVER=%%i
  echo !VENVVER! | findstr /i "alpha beta rc a0 a1 a2 a3 a4 a5" >nul && (
    echo Removing old venv ^(pre-release Python^)...
    rmdir /s /q venv
  )
)

if not exist "venv\Scripts\python.exe" (
  echo Creating venv with %PYEXE% ...
  %PYEXE% -m venv venv
)

call venv\Scripts\activate.bat
goto :install_deps

:install_deps
call venv\Scripts\activate.bat 2>nul
python -m ensurepip --upgrade >nul 2>&1
python -m pip install --upgrade "pip>=24,<26" -q
echo Installing requirements...
pip install -r requirements.txt
if errorlevel 1 (
  echo.
  echo Setup failed. Try:
  echo   Remove-Item -Recurse -Force venv
  echo   scripts\run_backend.bat setup
  echo Stable Python: https://www.python.org/downloads/
  pause
  exit /b 1
)

echo.
echo Setup complete. Starting server...
echo.
python -m uvicorn main:app --reload --host 0.0.0.0 --port 8000
pause
exit /b 0

REM ---------- Helpers ----------
:find_stable_python
set PYEXE=
for %%V in (3.12 3.11) do (
  if "!PYEXE!"=="" call :try_py %%V
)
if "%PYEXE%"=="" (
  echo ERROR: Install stable Python 3.12 from https://www.python.org/downloads/
  echo Then run: py -0p
  pause
  exit /b 1
)
echo Using %PYEXE%
%PYEXE% --version
exit /b 0

:try_py
where py >nul 2>&1 || exit /b 0
for /f "delims=" %%i in ('py -%~1 -c "import sys; print(sys.version)" 2^>nul') do set VER=%%i
if not defined VER exit /b 0
echo !VER! | findstr /i "alpha beta rc a0 a1 a2 a3 a4 a5" >nul && exit /b 0
set PYEXE=py -%~1
exit /b 0
