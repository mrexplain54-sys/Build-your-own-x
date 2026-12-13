#!/usr/bin/env bash
set -euo pipefail

repo_root="$(git rev-parse --show-toplevel)"
log_dir="${HERMES_LOG_DIR:-${repo_root}/logs}"
pid_file="${HERMES_PID_FILE:-${log_dir}/hermes.pid}"

if command -v hermes >/dev/null 2>&1; then
  hermes gateway stop
fi

if [[ -f "$pid_file" ]]; then
  pid=""
  read -r pid < "$pid_file" || true
  if [[ "$pid" =~ ^[0-9]+$ ]] && kill -0 "$pid" 2>/dev/null; then
    kill "$pid"
  fi
  rm -f -- "$pid_file"
fi

echo "Hermes stopped."
