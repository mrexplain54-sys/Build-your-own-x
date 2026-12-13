#!/usr/bin/env bash
set -euo pipefail

repo_root="$(git rev-parse --show-toplevel)"
dry_run="${STOP_SESSION_DRY_RUN:-0}"

stop_service() {
  local script="$1"
  local path="${repo_root}/scripts/${script}"

  if [[ -x "$path" ]]; then
    if [[ "$dry_run" == "1" ]]; then
      echo "Would run $path"
    else
      bash "$path"
    fi
  fi
}

stop_service stop_hermes.sh
stop_service stop_n8n.sh

if [[ -z "${CODESPACE_NAME:-}" ]]; then
  echo "Stop session failed: CODESPACE_NAME is unavailable." >&2
  exit 1
fi

if [[ "$dry_run" == "1" ]]; then
  echo "Would stop Codespace ${CODESPACE_NAME}"
  exit 0
fi

gh codespace stop -c "$CODESPACE_NAME"
