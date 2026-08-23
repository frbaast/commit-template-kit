#!/usr/bin/env bash
set -euo pipefail

usage() {
  cat <<'USAGE'
usage: check-commit-msg.sh <message-file>

Validates the first non-comment line of a Git commit message.
Exit codes:
  0 valid
  1 invalid message
  2 usage or file error
USAGE
}

if [[ ${1:-} == '--help' || ${1:-} == '-h' ]]; then
  usage
  exit 0
fi

if [[ $# -ne 1 ]]; then
  usage >&2
  exit 2
fi

message_file=$1
if [[ ! -f "$message_file" ]]; then
  printf 'error: message file not found: %s\n' "$message_file" >&2
  exit 2
fi

script_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
repo_root=$(cd -- "$script_dir/.." && pwd)
scope_file="$repo_root/config/commit-scopes.txt"

subject=''
while IFS= read -r line || [[ -n "$line" ]]; do
  line=${line%$'\r'}
  if [[ -z "${line//[[:space:]]/}" ]]; then
    continue
  fi
  if [[ $line == \#* ]]; then
    continue
  fi
  subject=$line
  break
done < "$message_file"

if [[ -z "$subject" ]]; then
  printf 'error: message has no subject line\n' >&2
  exit 1
fi

if (( ${#subject} > 72 )); then
  printf 'error: subject is %d characters; limit is 72\n' "${#subject}" >&2
  exit 1
fi

if [[ $subject == *. ]]; then
  printf 'error: subject must not end with a period\n' >&2
  exit 1
fi

pattern='^(feat|fix|docs|test|refactor|chore|build|ci|perf)(\(([a-z0-9-]+)\))?: [a-z0-9].{2,}$'
if [[ ! $subject =~ $pattern ]]; then
  printf 'error: expected <type>(<scope>): <summary>\n' >&2
  printf 'got: %s\n' "$subject" >&2
  exit 1
fi

scope=${BASH_REMATCH[3]:-}
if [[ -n "$scope" ]]; then
  if [[ ! -f "$scope_file" ]]; then
    printf 'error: scope list not found: %s\n' "$scope_file" >&2
    exit 2
  fi
  found=0
  while IFS= read -r allowed || [[ -n "$allowed" ]]; do
    allowed=${allowed%%#*}
    allowed=${allowed//[[:space:]]/}
    if [[ -z "$allowed" ]]; then
      continue
    fi
    if [[ $allowed == "$scope" ]]; then
      found=1
      break
    fi
  done < "$scope_file"
  if [[ $found -eq 0 ]]; then
    printf 'error: unknown scope: %s\n' "$scope" >&2
    exit 1
  fi
fi

printf 'valid commit subject: %s\n' "$subject"
