@echo off
setlocal

set PORT=8080
cd /d "%~dp0.."

set "FOUND="
for /f "tokens=5" %%p in ('netstat -ano ^| findstr ":%PORT% " ^| findstr LISTENING') do (
  set "FOUND=1"
  echo Stopping PID %%p on port %PORT%...
  taskkill /F /PID %%p >nul 2>&1
)

if not defined FOUND (
  echo No process listening on port %PORT%.
) else (
  echo Stopped.
)

endlocal
