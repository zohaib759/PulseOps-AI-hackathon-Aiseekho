@echo off
cd /d "%~dp0..\frontend\pulseops_app"

where flutter >nul 2>&1 || (
  echo ERROR: Flutter not in PATH. Install from https://docs.flutter.dev/get-started/install/windows
  pause
  exit /b 1
)

REM Usage: run_frontend.bat          - Chrome (default)
REM        run_frontend.bat chrome
REM        run_frontend.bat windows
REM        run_frontend.bat devices
set TARGET=%~1
if "%TARGET%"=="" set TARGET=chrome

echo.
echo PulseOps AI - Flutter frontend
echo ==============================
echo.

if not exist "android\app\build.gradle.kts" (
  echo Creating platform folders ^(first time only^)...
  flutter create . --project-name pulseops_app
)

echo Running flutter pub get...
call flutter pub get
if errorlevel 1 (
  echo pub get FAILED.
  pause
  exit /b 1
)

if /i "%TARGET%"=="devices" (
  flutter devices
  echo.
  echo Then run: flutter run -d DEVICE_ID --dart-define=PULSEOPS_API=http://127.0.0.1:8000
  pause
  exit /b 0
)

if /i "%TARGET%"=="windows" (
  set DEVICE=windows
  set API=http://127.0.0.1:8000
) else (
  set DEVICE=chrome
  set API=http://127.0.0.1:8000
)

echo.
echo Starting app on %DEVICE% ...
echo Backend should be running at %API%
echo DO NOT close this window - errors appear here.
echo.
call flutter run -d %DEVICE% --dart-define=PULSEOPS_API=%API%

echo.
if errorlevel 1 (
  echo Build/run FAILED. Try: run_frontend.bat chrome
  echo Or list devices: run_frontend.bat devices
) else (
  echo App exited.
)
pause
