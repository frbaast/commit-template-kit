#!/usr/bin/env bash
set -euo pipefail

repo_root=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
checker="$repo_root/bin/check-commit-msg.sh"
tmp_dir=$(mktemp -d)
trap 'rm -rf "$tmp_dir"' EXIT

printf 'fix(tests): cover scope parsing\n' > "$tmp_dir/valid.txt"
"$checker" "$tmp_dir/valid.txt" >/dev/null

printf 'fix(nope): cover scope parsing\n' > "$tmp_dir/invalid.txt"
if "$checker" "$tmp_dir/invalid.txt" >/dev/null 2>&1; then
  printf 'expected unknown scope to fail\n' >&2
  exit 1
fi

printf 'scope guard passed\n'
