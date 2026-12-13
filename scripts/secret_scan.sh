#!/usr/bin/env bash
set -euo pipefail

repo_root="$(git rev-parse --show-toplevel)"
cd "$repo_root"

mapfile -t files < <(
  {
    git ls-files --cached
    git ls-files --others --exclude-standard
    git ls-files --others --ignored --exclude-standard
  } |
    grep -vE '^(\.git/|\.setup_state\.tmp\.md$|scripts/(check_secret|secret_scan)\.sh$)' |
    sort -u
)

if ((${#files[@]} == 0)); then
  echo "Secret scan: no files to scan."
  exit 0
fi

for file in "${files[@]}"; do
  bash scripts/check_secret.sh "$file"
done

echo "Secret scan passed."
