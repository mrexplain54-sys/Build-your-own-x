#!/usr/bin/env bash
set -euo pipefail

if [[ $# -ne 1 ]]; then
  echo "Usage: $0 <file>" >&2
  exit 2
fi

target="$1"
if [[ ! -f "$target" ]]; then
  echo "Secret check failed: file not found: $target" >&2
  exit 1
fi

secret_pattern='(AKIA[0-9A-Z]{16}|gh[pousr]_[A-Za-z0-9]{20,}|sk-[A-Za-z0-9]{20,}|AIza[0-9A-Za-z_-]{35}|-----BEGIN (RSA |EC |OPENSSH )?PRIVATE KEY-----|[A-Za-z0-9_-]*(API_KEY|API_TOKEN|ACCESS_TOKEN|PASSWORD)[A-Za-z0-9_-]*[[:space:]]*=[[:space:]]*["'"'"'][^"'"'"']{8,})'

if matches="$(grep -nH -I -E "$secret_pattern" "$target" 2>/dev/null)"; then
  echo "Secret check failed: potential secret detected in $target." >&2
  echo "$matches" >&2
  exit 1
fi

echo "Secret check passed: $target"
