@echo off
cd /d "%~dp0..\frontend\pulseops_app"
echo Initializing Flutter platform folders...
flutter create . --project-name pulseops_app
flutter pub get
echo.
echo Run on Chrome (easiest):
echo   flutter run -d chrome --dart-define=PULSEOPS_API=http://127.0.0.1:8000
echo.
echo Run on Android emulator:
echo   flutter run --dart-define=PULSEOPS_API=http://10.0.2.2:8000
pause
