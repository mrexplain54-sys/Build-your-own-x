#!/usr/bin/env bash
set -euo pipefail

alert_seconds="${SESSION_TIMER_ALERT_SECONDS:-6600}"
stop_seconds="${SESSION_TIMER_STOP_SECONDS:-7200}"

if [[ ! "$alert_seconds" =~ ^[0-9]+$ ]] ||
   [[ ! "$stop_seconds" =~ ^[0-9]+$ ]]; then
  echo "Session timer failed: durations must be non-negative integers." >&2
  exit 1
fi
if ((stop_seconds <= alert_seconds)); then
  echo "Session timer failed: stop duration must exceed alert duration." >&2
  exit 1
fi

repo_root="$(git rev-parse --show-toplevel)"
env_file="${HOME}/.hermes/.env"

get_env_value() {
  local key="$1"
  awk -F= -v key="$key" '
    $1 == key {
      sub(/^[^=]*=/, "")
      print
      exit
    }
  ' "$env_file"
}

send_telegram_alert() {
  [[ -f "$env_file" ]] || return 0

  local token users user
  token="$(get_env_value TELEGRAM_BOT_TOKEN)"
  users="$(get_env_value TELEGRAM_ALLOWED_USERS)"
  [[ -n "$token" && -n "$users" ]] || return 0

  IFS=',' read -r -a allowed_users <<< "$users"
  for user in "${allowed_users[@]}"; do
    [[ -n "$user" ]] || continue
    curl -fsS -X POST "https://api.telegram.org/bot${token}/sendMessage" \
      --data-urlencode "chat_id=$user" \
      --data-urlencode "text=Codespace session has 10 minutes remaining. It will stop automatically at the 2-hour limit." \
      >/dev/null
  done
}

sleep "$alert_seconds"
send_telegram_alert
sleep "$((stop_seconds - alert_seconds))"

if [[ "${SESSION_TIMER_DRY_RUN:-0}" == "1" ]]; then
  echo "Session timer dry run complete."
  exit 0
fi

bash "$repo_root/scripts/stop_session.sh"
