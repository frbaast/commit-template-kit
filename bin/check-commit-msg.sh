#!/usr/bin/env bash
set -euo pipefail

if [[ $# -ne 1 ]]; then
  printf 'usage: %s <message-file>\n' "$0" >&2
  exit 2
fi

message_file=$1
if [[ ! -f "$message_file" ]]; then
  printf 'error: message file not found\n' >&2
  exit 2
fi

subject=$(grep -v '^[[:space:]]*#' "$message_file" | grep -v '^[[:space:]]*$' | head -n 1 || true)
if [[ -z "$subject" ]]; then
  printf 'error: message has no subject line\n' >&2
  exit 1
fi

pattern='^(feat|fix|docs|test|refactor|chore): [a-z0-9].{2,}$'
if [[ ! $subject =~ $pattern ]]; then
  printf 'error: expected <type>: <summary>\n' >&2
  exit 1
fi

printf 'valid commit subject: %s\n' "$subject"
