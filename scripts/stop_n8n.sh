#!/usr/bin/env bash
set -euo pipefail

container_name="${N8N_CONTAINER_NAME:-build-your-own-x-n8n}"

if ! command -v docker >/dev/null 2>&1; then
  echo "n8n stop failed: docker is unavailable." >&2
  exit 1
fi
if ! docker info >/dev/null 2>&1; then
  echo "n8n stop failed: Docker daemon is unavailable." >&2
  exit 1
fi

if docker inspect "$container_name" >/dev/null 2>&1; then
  docker rm -f "$container_name" >/dev/null
fi

echo "n8n stopped."
