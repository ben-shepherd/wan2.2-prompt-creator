@echo off
setlocal

set PORT=8765
cd /d "%~dp0.."

if not exist "docs\index.html" (
  echo docs\index.html not found. Run this from the repo with a docs/ folder.
  exit /b 1
)

set "PYTHON_EXE="
where python >nul 2>&1 && for /f "delims=" %%i in ('where python') do (
  set "PYTHON_EXE=%%i"
  goto :have_python
)
if exist "%LOCALAPPDATA%\Programs\Python\Python312\python.exe" set "PYTHON_EXE=%LOCALAPPDATA%\Programs\Python\Python312\python.exe"
if exist "%LOCALAPPDATA%\Programs\Python\Python313\python.exe" set "PYTHON_EXE=%LOCALAPPDATA%\Programs\Python\Python313\python.exe"

:have_python
if not defined PYTHON_EXE (
  echo Python is not on PATH. Install Python 3.12+ and retry.
  exit /b 1
)

echo.
echo GitHub Pages preview at http://localhost:%PORT%/
echo Serving docs\ — Ctrl+C to stop.
echo.

"%PYTHON_EXE%" -m http.server %PORT% --directory docs

endlocal
