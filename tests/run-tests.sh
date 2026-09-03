#!/usr/bin/env bash
set -euo pipefail

repo_root=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
checker="$repo_root/bin/check-commit-msg.sh"
installer="$repo_root/bin/install-commit-template.sh"
tmp_dir=$(mktemp -d)
trap 'rm -rf "$tmp_dir"' EXIT

pass_count=0
fail_count=0

pass() {
  pass_count=$((pass_count + 1))
  printf 'ok - %s\n' "$1"
}

fail() {
  fail_count=$((fail_count + 1))
  printf 'not ok - %s\n' "$1" >&2
}

run_case() {
  local name=$1 expected=$2 message=$3
  local file="$tmp_dir/message.txt"
  printf '%s\n' "$message" > "$file"
  set +e
  "$checker" "$file" >/dev/null 2>&1
  local status=$?
  set -e
  if [[ $status -eq $expected ]]; then
    pass "$name"
  else
    fail "$name (expected $expected, got $status)"
  fi
}

run_case 'accepts valid subject' 0 'feat(cli): add install command'
run_case 'accepts missing scope' 0 'docs: explain template setup'
run_case 'rejects unknown scope' 1 'feat(unknown): add thing'
run_case 'rejects missing colon' 1 'feat add thing'
run_case 'rejects trailing period' 1 'fix(tests): stop flake.'
run_case 'rejects empty message' 1 '# only comments'

if [[ -f "$checker" ]]; then
  pass 'checker exists'
else
  fail 'checker exists'
fi

if [[ -f "$installer" ]]; then
  pass 'installer exists'
else
  fail 'installer exists'
fi

repo="$tmp_dir/repo"
git init -q "$repo"
(
  cd "$repo"
  "$installer" >/dev/null
  first=$(git config --get commit.template)
  "$installer" >/dev/null
  second=$(git config --get commit.template)
  [[ -n "$first" && "$first" == "$second" ]]
)
pass 'installer is idempotent'

printf '\n%d passed, %d failed\n' "$pass_count" "$fail_count"
if [[ $fail_count -ne 0 ]]; then
  exit 1
fi
