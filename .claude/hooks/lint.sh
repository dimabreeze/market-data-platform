#!/usr/bin/env bash
# Runs after Claude edits or writes a file.
# Python files: ruff fix + format. Lint errors are sent back to Claude (exit 2).
set -uo pipefail

file=$(jq -r '.tool_input.file_path // empty')
[[ -z "$file" || "$file" != *.py ]] && exit 0
command -v uv >/dev/null || exit 0

uv run --quiet ruff format "$file" >/dev/null 2>&1
if ! out=$(uv run --quiet ruff check --fix "$file" 2>&1); then
  echo "ruff found problems in $file:" >&2
  echo "$out" >&2
  exit 2
fi
exit 0
