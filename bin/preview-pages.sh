#!/usr/bin/env bash
set -euo pipefail

PORT="${PAGES_PORT:-8765}"
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

if [[ ! -f docs/index.html ]]; then
  echo "docs/index.html not found. Run this from the repo with a docs/ folder." >&2
  exit 1
fi

if command -v python3 >/dev/null 2>&1; then
  PYTHON_EXE="$(command -v python3)"
elif command -v python >/dev/null 2>&1; then
  PYTHON_EXE="$(command -v python)"
else
  echo "Python is not on PATH. Install Python 3.12+ and retry." >&2
  exit 1
fi

echo
echo "GitHub Pages preview at http://localhost:${PORT}/"
echo "Serving docs/ — Ctrl+C to stop."
echo

exec "$PYTHON_EXE" -m http.server "$PORT" --directory docs
