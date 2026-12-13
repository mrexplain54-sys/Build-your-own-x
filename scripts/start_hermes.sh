#!/usr/bin/env bash
set -euo pipefail

repo_root="$(git rev-parse --show-toplevel)"
log_dir="${HERMES_LOG_DIR:-${repo_root}/logs}"
pid_file="${HERMES_PID_FILE:-${log_dir}/hermes.pid}"
host="${HERMES_HOST:-0.0.0.0}"
port="${HERMES_PORT:-9119}"

if [[ ! "$port" =~ ^[0-9]+$ ]] || ((port < 1 || port > 65535)); then
  echo "Hermes start failed: HERMES_PORT must be an integer from 1 to 65535." >&2
  exit 1
fi
if [[ "$host" != *[^[:space:]]* ]]; then
  echo "Hermes start failed: HERMES_HOST cannot be empty." >&2
  exit 1
fi

mkdir -p "$log_dir"
if [[ -f "$pid_file" ]]; then
  pid=""
  read -r pid < "$pid_file" || true
  if [[ "$pid" =~ ^[0-9]+$ ]] && kill -0 "$pid" 2>/dev/null; then
    echo "Hermes is already running (PID $pid)."
    exit 0
  fi
  rm -f -- "$pid_file"
fi

nohup hermes webapp \
  --host "$host" \
  --port "$port" \
  --no-open \
  --skip-build \
  >> "${log_dir}/hermes.log" 2>&1 &
hermes_pid=$!
printf '%s\n' "$hermes_pid" > "$pid_file"

for _ in {1..30}; do
  if curl -fsS --max-time 2 "http://127.0.0.1:${port}/" >/dev/null 2>&1; then
    echo "Hermes Web UI started on ${host}:${port} (PID ${hermes_pid})."
    exit 0
  fi
  if ! kill -0 "$hermes_pid" 2>/dev/null; then
    rm -f -- "$pid_file"
    echo "Hermes start failed; inspect ${log_dir}/hermes.log." >&2
    exit 1
  fi
  sleep 1
done

rm -f -- "$pid_file"
hermes gateway stop >/dev/null 2>&1 || true
kill "$hermes_pid" 2>/dev/null || true
echo "Hermes start failed: no HTTP listener on 127.0.0.1:${port}; inspect ${log_dir}/hermes.log." >&2
exit 1
