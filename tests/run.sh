#!/usr/bin/env bash
# shellcheck shell=bash
set -euo pipefail

ROOT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"

"${ROOT_DIR}/scripts/validate.sh"

out="$("${ROOT_DIR}/scripts/swatch.sh" --no-color --columns 2)"
if ! grep -q '^prompt' <<<"$out"; then
  printf 'swatch output is missing prompt\n' >&2
  exit 1
fi
if ! grep -q 'POST /hooks/github' <<<"$out"; then
  printf 'swatch output is missing the sample payload\n' >&2
  exit 1
fi

env_out="$(NO_COLOR=1 "${ROOT_DIR}/scripts/swatch.sh" --columns 2)"
if ! grep -q '^prompt' <<<"$env_out"; then
  printf 'NO_COLOR output is missing prompt\n' >&2
  exit 1
fi
if grep -q $'\033' <<<"$env_out"; then
  printf 'NO_COLOR output contains ANSI escapes\n' >&2
  exit 1
fi

if "${ROOT_DIR}/scripts/swatch.sh" --columns 0 >/dev/null 2>&1; then
  printf 'columns 0 should fail\n' >&2
  exit 1
fi

printf 'all tests passed\n'
