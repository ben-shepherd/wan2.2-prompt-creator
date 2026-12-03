@echo off
setlocal

set IMAGE=wan-prompt-creator:0.1
set NAME=wan-prompt
set PORT=8080
set OLLAMA_ADDRESS=http://host.docker.internal:11434
set OLLAMA_MODEL=reefer/monicacodestral22b:latest

cd /d "%~dp0"

docker info >nul 2>&1
if errorlevel 1 (
  echo Docker is not running. Starting Docker Desktop...
  start "" "%LOCALAPPDATA%\Programs\DockerDesktop\Docker Desktop.exe"
  echo Waiting for Docker...
  :wait_docker
  timeout /t 3 /nobreak >nul
  docker info >nul 2>&1
  if errorlevel 1 goto wait_docker
)

docker image inspect %IMAGE% >nul 2>&1
if errorlevel 1 (
  echo Building %IMAGE%...
  docker build -t %IMAGE% .
  if errorlevel 1 (
    echo Docker build failed.
    exit /b 1
  )
)

docker inspect %NAME% >nul 2>&1
if errorlevel 1 (
  echo Creating and starting %NAME%...
  docker run --name %NAME% --hostname=%NAME% -p %PORT%:8080 ^
    -e OLLAMA_ADDRESS=%OLLAMA_ADDRESS% ^
    -e OLLAMA_MODEL=%OLLAMA_MODEL% ^
    -d %IMAGE%
) else (
  echo Starting %NAME%...
  docker start %NAME%
)

if errorlevel 1 (
  echo Failed to start %NAME%.
  exit /b 1
)

echo.
echo App running at http://localhost:%PORT%
endlocal
