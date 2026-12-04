@echo off
setlocal

set PORT=8080
set OLLAMA_ADDRESS=http://localhost:11434
set OLLAMA_MODEL=reefer/monicacodestral22b:latest

cd /d "%~dp0.."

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

if not exist ".venv\Scripts\python.exe" (
  echo Creating virtualenv with %PYTHON_EXE%...
  "%PYTHON_EXE%" -m venv .venv
  if errorlevel 1 (
    echo Failed to create .venv
    exit /b 1
  )
  echo Installing dependencies...
  ".venv\Scripts\python.exe" -m pip install -e .
  if errorlevel 1 (
    echo Failed to install dependencies.
    exit /b 1
  )
)

echo.
echo App starting at http://localhost:%PORT%
echo Ollama: %OLLAMA_ADDRESS%  model: %OLLAMA_MODEL%
echo.

".venv\Scripts\python.exe" -m uvicorn app.main:app --host 0.0.0.0 --port %PORT%

endlocal
