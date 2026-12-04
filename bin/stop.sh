#!/usr/bin/env bash
set -euo pipefail

PORT="${PORT:-8080}"
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

pids=()
if command -v lsof >/dev/null 2>&1; then
  while IFS= read -r pid; do
    [[ -n "$pid" ]] && pids+=("$pid")
  done < <(lsof -tiTCP:"$PORT" -sTCP:LISTEN 2>/dev/null || true)
elif command -v fuser >/dev/null 2>&1; then
  while IFS= read -r pid; do
    [[ -n "$pid" ]] && pids+=("$pid")
  done < <(fuser -n tcp "$PORT" 2>/dev/null | tr ' ' '\n' || true)
else
  echo "Need lsof or fuser to stop the process on port ${PORT}." >&2
  exit 1
fi

if [[ ${#pids[@]} -eq 0 ]]; then
  echo "No process listening on port ${PORT}."
  exit 0
fi

for pid in "${pids[@]}"; do
  echo "Stopping PID ${pid} on port ${PORT}..."
  kill "$pid" 2>/dev/null || kill -9 "$pid" 2>/dev/null || true
done

echo "Stopped."
