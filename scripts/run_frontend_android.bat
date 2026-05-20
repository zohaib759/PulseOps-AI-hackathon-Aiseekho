@echo off
cd /d "%~dp0..\frontend\pulseops_app"

where flutter >nul 2>&1 || (
  echo Flutter not found. Install Flutter + Android Studio first.
  echo See: docs\MOBILE_SETUP.md
  pause
  exit /b 1
)

echo.
echo PulseOps AI - Android
echo =====================
echo.

flutter pub get

echo Checking devices...
flutter devices
echo.

set API=http://10.0.2.2:8000
echo Using API URL for ANDROID EMULATOR: %API%
echo.
echo PHYSICAL PHONE? Edit this script or run manually with your PC IP, e.g.:
echo   flutter run --dart-define=PULSEOPS_API=http://192.168.1.50:8000
echo   Find IP: ipconfig  ^(look for IPv4 on Wi-Fi^)
echo.
echo Backend must run with: scripts\run_backend.bat  ^(listens on all interfaces^)
echo.

flutter run --dart-define=PULSEOPS_API=%API%

pause
