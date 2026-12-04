@echo off
setlocal

cd /d "%~dp0.."

call "%~dp0stop.bat"
timeout /t 1 /nobreak >nul
call "%~dp0start.bat"

endlocal
