#!/usr/bin/env bash
set -euo pipefail

secrets_file="${1:-./secrets.txt}"
hermes_dir="${HOME}/.hermes"
env_file="${hermes_dir}/.env"

if [[ ! -f "$secrets_file" ]]; then
  echo "Secret import failed: $secrets_file not found." >&2
  exit 1
fi
if [[ -L "$secrets_file" ]]; then
  echo "Secret import failed: $secrets_file must not be a symbolic link." >&2
  exit 1
fi
if ! command -v shred >/dev/null 2>&1; then
  echo "Secret import failed: shred is unavailable." >&2
  exit 1
fi
if ! command -v python3 >/dev/null 2>&1; then
  echo "Secret import failed: python3 is unavailable." >&2
  exit 1
fi

umask 077
mkdir -p "$hermes_dir"
chmod 700 "$hermes_dir"

tmp_import="$(mktemp "${hermes_dir}/.import.XXXXXX")"
tmp_merged="$(mktemp "${hermes_dir}/.env.XXXXXX")"
trap 'rm -f -- "$tmp_import" "$tmp_merged"' EXIT

declare -A allowed_keys=()
for key in \
  GROQ_API_KEY_1 GROQ_API_KEY_2 GROQ_API_KEY_3 \
  GEMINI_API_KEY_1 GEMINI_API_KEY_2 GEMINI_API_KEY_3 \
  TELEGRAM_BOT_TOKEN TELEGRAM_ALLOWED_USERS \
  DB_TYPE DB_POSTGRESDB_HOST DB_POSTGRESDB_PORT DB_POSTGRESDB_DATABASE \
  DB_POSTGRESDB_USER DB_POSTGRESDB_PASSWORD DB_POSTGRESDB_SSL_ENABLED \
  N8N_MCP_TOKEN N8N_ENCRYPTION_KEY \
  CLOUDFLARE_ACCOUNT_ID CLOUDFLARE_D1_DB_ID CLOUDFLARE_API_TOKEN
do
  allowed_keys["$key"]=1
done

declare -A imported_values=()
declare -a imported_order=()

while IFS= read -r line || [[ -n "$line" ]]; do
  line="${line//$'\r'/}"
  line="${line#"${line%%[![:space:]]*}"}"
  line="${line%"${line##*[![:space:]]}"}"
  [[ -z "$line" || "$line" == \#* ]] && continue
  [[ "$line" == export\ * ]] && line="${line#export }"

  if [[ "$line" != *=* ]]; then
    echo "Secret import failed: invalid line in $secrets_file." >&2
    exit 1
  fi

  key="${line%%=*}"
  value="${line#*=}"
  key="${key#"${key%%[![:space:]]*}"}"
  key="${key%"${key##*[![:space:]]}"}"
  value="${value#"${value%%[![:space:]]*}"}"
  value="${value%"${value##*[![:space:]]}"}"

  case "$key" in
    GEMINI_API_KEY[1-3])
      key="GEMINI_API_KEY_${key#GEMINI_API_KEY}"
      ;;
    GEMINI_KEY_[1-3])
      key="GEMINI_API_KEY_${key#GEMINI_KEY_}"
      ;;
    GROQ_API_KEY[1-3])
      key="GROQ_API_KEY_${key#GROQ_API_KEY}"
      ;;
    GROQ_KEY_[1-3])
      key="GROQ_API_KEY_${key#GROQ_KEY_}"
      ;;
  esac

  if [[ ! "$key" =~ ^[A-Z][A-Z0-9_]*$ ]] ||
     [[ -z "${allowed_keys[$key]+x}" ]]; then
    echo "Secret import failed: unsupported key in $secrets_file." >&2
    exit 1
  fi
  if [[ -z "$value" ]]; then
    echo "Secret import failed: empty value for $key." >&2
    exit 1
  fi

  if [[ -z "${imported_values[$key]+x}" ]]; then
    imported_order+=("$key")
  fi
  imported_values["$key"]="$value"
done < "$secrets_file"

n8n_key_present=false
if [[ -f "$env_file" ]]; then
  while IFS= read -r line || [[ -n "$line" ]]; do
    if [[ "$line" == *=* ]]; then
      existing_key="${line%%=*}"
      existing_value="${line#*=}"
      if [[ "$existing_key" == "N8N_ENCRYPTION_KEY" && -n "$existing_value" ]]; then
        n8n_key_present=true
      fi
      if [[ -n "${imported_values[$existing_key]+x}" ]]; then
        continue
      fi
    fi
    printf '%s\n' "$line" >> "$tmp_merged"
  done < "$env_file"
fi

for key in "${imported_order[@]}"; do
  printf '%s=%s\n' "$key" "${imported_values[$key]}" >> "$tmp_merged"
  if [[ "$key" == "N8N_ENCRYPTION_KEY" ]]; then
    n8n_key_present=true
  fi
done

if [[ "$n8n_key_present" == false ]]; then
  n8n_key="$(python3 -c 'import secrets; print(secrets.token_urlsafe(32))')"
  printf 'N8N_ENCRYPTION_KEY=%s\n' "$n8n_key" >> "$tmp_merged"
fi

chmod 600 "$tmp_merged"
mv -f "$tmp_merged" "$env_file"
chmod 600 "$env_file"
shred -u -- "$secrets_file"

echo "Secrets imported into $env_file; source secrets.txt was shredded."
