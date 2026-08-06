#!/usr/bin/env bash
set -euo pipefail

usage() {
  printf 'usage: %s [template-path]\n' "$(basename "$0")"
}

if [[ ${1:-} == '--help' || ${1:-} == '-h' ]]; then
  usage
  exit 0
fi

if ! git rev-parse --show-toplevel >/dev/null 2>&1; then
  printf 'error: run this script inside a Git repository\n' >&2
  exit 1
fi

repo_root=$(git rev-parse --show-toplevel)
template=${1:-"$repo_root/.gitmessage"}

if [[ ! -f "$template" ]]; then
  printf 'error: template not found: %s\n' "$template" >&2
  exit 1
fi

git_dir=$(git rev-parse --absolute-git-dir)
target="$git_dir/commit-template"

cp "$template" "$target"
git config commit.template "$target"

printf 'installed commit template: %s\n' "$target"
printf 'active template: %s\n' "$(git config --get commit.template)"
