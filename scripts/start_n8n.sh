#!/usr/bin/env bash
set -euo pipefail

repo_root="$(git rev-parse --show-toplevel)"
log_dir="${N8N_LOG_DIR:-${repo_root}/logs}"
container_name="${N8N_CONTAINER_NAME:-build-your-own-x-n8n}"
env_file="${HERMES_ENV_FILE:-${HOME}/.hermes/.env}"
host="${N8N_HOST:-0.0.0.0}"
port="${N8N_PORT:-5678}"

if [[ ! "$port" =~ ^[0-9]+$ ]] || ((port < 1 || port > 65535)); then
  echo "n8n start failed: N8N_PORT must be an integer from 1 to 65535." >&2
  exit 1
fi
if [[ "$host" != *[^[:space:]]* ]]; then
  echo "n8n start failed: N8N_HOST cannot be empty." >&2
  exit 1
fi
if [[ ! -f "$env_file" ]]; then
  echo "n8n start failed: $env_file not found." >&2
  exit 1
fi
if [[ -L "$env_file" ]]; then
  echo "n8n start failed: $env_file must not be a symbolic link." >&2
  exit 1
fi
if ! command -v docker >/dev/null 2>&1; then
  echo "n8n start failed: docker is unavailable." >&2
  exit 1
fi
if ! docker info >/dev/null 2>&1; then
  echo "n8n start failed: Docker daemon is unavailable." >&2
  exit 1
fi

required_keys=(
  DB_POSTGRESDB_HOST
  DB_POSTGRESDB_PORT
  DB_POSTGRESDB_DATABASE
  DB_POSTGRESDB_USER
  DB_POSTGRESDB_PASSWORD
  N8N_ENCRYPTION_KEY
)
for key in "${required_keys[@]}"; do
  if ! awk -F= -v key="$key" '$1 == key && substr($0, index($0, "=") + 1) != "" { found = 1 } END { exit found ? 0 : 1 }' "$env_file"; then
    echo "n8n start failed: missing required key $key in $env_file." >&2
    exit 1
  fi
done

mkdir -p "$log_dir"
if docker inspect -f '{{.State.Running}}' "$container_name" 2>/dev/null | grep -qx true; then
  echo "n8n is already running (container $container_name)."
  exit 0
fi

docker rm -f "$container_name" >/dev/null 2>&1 || true

if [[ -n "${CODESPACE_NAME:-}" && -n "${GITHUB_CODESPACES_PORT_FORWARDING_DOMAIN:-}" ]]; then
  public_url="https://${CODESPACE_NAME}-${port}.${GITHUB_CODESPACES_PORT_FORWARDING_DOMAIN}"
else
  public_url="http://127.0.0.1:${port}"
fi

docker run -d \
  --name "$container_name" \
  --restart unless-stopped \
  --publish "${host}:${port}:5678" \
  --env-file "$env_file" \
  --env DB_TYPE=postgresdb \
  --env DB_POSTGRESDB_SSL_REJECT_UNAUTHORIZED=false \
  --env "WEBHOOK_URL=${public_url}/" \
  --env "N8N_EDITOR_BASE_URL=${public_url}/" \
  --volume n8n_data:/home/node/.n8n \
  docker.n8n.io/n8nio/n8n:latest \
  > "${log_dir}/n8n-container-id"

for _ in {1..60}; do
  if curl -fsS --max-time 2 "http://127.0.0.1:${port}/healthz" >/dev/null 2>&1; then
    echo "n8n started on ${host}:${port} (container ${container_name})."
    exit 0
  fi
  if [[ "$(docker inspect -f '{{.State.Running}}' "$container_name" 2>/dev/null || true)" != "true" ]]; then
    docker logs "$container_name" > "${log_dir}/n8n.log" 2>&1 || true
    echo "n8n start failed; inspect ${log_dir}/n8n.log." >&2
    exit 1
  fi
  sleep 1
done

docker logs "$container_name" > "${log_dir}/n8n.log" 2>&1 || true
docker rm -f "$container_name" >/dev/null 2>&1 || true
echo "n8n start failed: no HTTP listener on 127.0.0.1:${port}; inspect ${log_dir}/n8n.log." >&2
exit 1
