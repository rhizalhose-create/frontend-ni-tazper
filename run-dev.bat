@echo off
REM Quick launcher for Flutter app with localhost backend
REM Usage: run-dev.bat [device]
REM Example: run-dev.bat chrome

setlocal enabledelayedexpansion

REM Get device from argument or use chrome as default
set DEVICE=%1
if "%DEVICE%"=="" (
    set DEVICE=chrome
)

echo.
echo ==========================================
echo   Flutter Attendance System - Dev Mode
echo ==========================================
echo.
echo Environment: Development
echo Backend URL: http://localhost:3000
echo Device: %DEVICE%
echo.
echo Starting app...
echo.

REM Run flutter with development environment
flutter run -d %DEVICE% --dart-define=ENVIRONMENT=development

pause
