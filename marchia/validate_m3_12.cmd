@echo off
setlocal
cd /d "%~dp0"
powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -File "%~dp0validate_m3_12.ps1"
set "RESULT=%ERRORLEVEL%"
echo.
if "%RESULT%"=="0" (echo Validation completed. See logs.) else (echo Validation NOT completed successfully. See logs and errors.)
pause
exit /b %RESULT%
