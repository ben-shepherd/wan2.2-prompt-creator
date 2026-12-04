#!/usr/bin/env bash
set -euo pipefail

PORT="${PORT:-8080}"
export OLLAMA_ADDRESS="${OLLAMA_ADDRESS:-http://localhost:11434}"
export OLLAMA_MODEL="${OLLAMA_MODEL:-reefer/monicacodestral22b:latest}"

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

if ! command -v python3 >/dev/null 2>&1 && ! command -v python >/dev/null 2>&1; then
  echo "Python is not on PATH. Install Python 3.12+ and retry." >&2
  exit 1
fi

if command -v python3 >/dev/null 2>&1; then
  PYTHON_EXE="$(command -v python3)"
else
  PYTHON_EXE="$(command -v python)"
fi

VENV_PYTHON="$ROOT/.venv/bin/python"
if [[ ! -x "$VENV_PYTHON" ]]; then
  echo "Creating virtualenv with $PYTHON_EXE..."
  "$PYTHON_EXE" -m venv .venv
  echo "Installing dependencies..."
  "$VENV_PYTHON" -m pip install -e .
fi

echo
echo "App starting at http://localhost:${PORT}"
echo "Ollama: ${OLLAMA_ADDRESS}  model: ${OLLAMA_MODEL}"
echo

exec "$VENV_PYTHON" -m uvicorn app.main:app --host 0.0.0.0 --port "$PORT"
