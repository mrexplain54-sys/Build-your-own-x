#!/usr/bin/env bash
set -euo pipefail

repo_root="$(git rev-parse --show-toplevel)"
state_file="${SETUP_STATE_FILE:-${repo_root}/.setup_state.tmp.md}"
log_dir="${SESSION_START_LOG_DIR:-${repo_root}/logs}"
pid_file="${log_dir}/session_timer.pid"
message="${1:-${SESSION_START_MESSAGE:-Session started}}"

if [[ "$message" == *$'\n'* ]]; then
  echo "Session start failed: state message cannot contain newlines." >&2
  exit 1
fi
if ! command -v python3 >/dev/null 2>&1; then
  echo "Session start failed: python3 is unavailable." >&2
  exit 1
fi

mkdir -p "$(dirname "$state_file")" "$log_dir"
if [[ ! -f "$state_file" ]]; then
  cat > "$state_file" <<'EOF'
# Setup State

## (A) DONE

## (B) IN_PROGRESS

## (C) NEXT_TODO

EOF
fi

update_state() {
  local state_message="$1"
  python3 - "$state_file" "$state_message" <<'PY'
from pathlib import Path
import sys

path = Path(sys.argv[1])
message = sys.argv[2]
text = path.read_text()
done_header = "## (A) DONE"
progress_header = "## (B) IN_PROGRESS"

if done_header not in text or progress_header not in text:
    raise SystemExit("Setup state file has invalid section headers.")

done_start = text.index(done_header) + len(done_header)
progress_start = text.index(progress_header, done_start)
done_block = text[done_start:progress_start]
line = f"- {message}"

if line not in done_block.splitlines():
    text = (
        text[:progress_start].rstrip()
        + f"\n{line}\n\n"
        + text[progress_start:].lstrip()
    )

path.write_text(text)
PY
}

if [[ "${SESSION_START_DRY_RUN:-0}" == "1" ]]; then
  update_state "$message"
  echo "Session start dry run complete."
  exit 0
fi

if [[ -f "$pid_file" ]]; then
  pid=""
  read -r pid < "$pid_file" || true
  if [[ "$pid" =~ ^[0-9]+$ ]] && kill -0 "$pid" 2>/dev/null; then
    update_state "Session timer already running (PID $pid)"
    echo "Session timer already running."
    exit 0
  fi
fi

rm -f -- "$pid_file"
nohup bash "$repo_root/scripts/session_timer.sh" \
  >> "${log_dir}/session_timer.log" 2>&1 &
timer_pid=$!
printf '%s\n' "$timer_pid" > "$pid_file"

sleep 1
if ! kill -0 "$timer_pid" 2>/dev/null; then
  rm -f -- "$pid_file"
  echo "Session start failed: session timer exited immediately." >&2
  exit 1
fi

update_state "Session timer started (PID $timer_pid)"
echo "Session timer started."
