#!/usr/bin/env bash
set -euo pipefail

repo_root="$(git rev-parse --show-toplevel)"
cd "$repo_root"

secret_pattern='(AKIA[0-9A-Z]{16}|gh[pousr]_[A-Za-z0-9]{20,}|sk-[A-Za-z0-9]{20,}|AIza[0-9A-Za-z_-]{35}|-----BEGIN (RSA |EC |OPENSSH )?PRIVATE KEY-----|[A-Za-z0-9_-]*(API_KEY|API_TOKEN|ACCESS_TOKEN|PASSWORD)[A-Za-z0-9_-]*[[:space:]]*=[[:space:]]*["'"'"'][^"'"'"']{8,})'

mapfile -t files < <(
  git ls-files --cached --others --exclude-standard |
    grep -vE '^(\.git/|\.setup_state\.tmp\.md$|scripts/secret_scan\.sh$)' |
    sort -u
)

if ((${#files[@]} == 0)); then
  echo "Secret scan: no files to scan."
  exit 0
fi

matches="$(
  grep -nH -I -E "$secret_pattern" "${files[@]}" 2>/dev/null || true
)"

if [[ -n "$matches" ]]; then
  echo "Secret scan failed: potential secrets detected." >&2
  echo "$matches" >&2
  exit 1
fi

echo "Secret scan passed."
