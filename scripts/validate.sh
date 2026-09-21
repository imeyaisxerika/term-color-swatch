#!/usr/bin/env bash
# shellcheck shell=bash
set -euo pipefail

ROOT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
CONFIG="${ROOT_DIR}/colors.toml"

fail() {
  printf 'validate: %s\n' "$*" >&2
  exit 1
}

[[ -f "$CONFIG" ]] || fail "missing colors.toml"

python3 - "$CONFIG" <<'PY'
import sys
import tomllib
from pathlib import Path

path = Path(sys.argv[1])
data = tomllib.loads(path.read_text(encoding="utf-8"))
required = {
    "prompt",
    "command",
    "path",
    "success",
    "warning",
    "error",
    "muted",
    "accent",
}
colors = data.get("colors", {})
missing = required - set(colors)
if missing:
    raise SystemExit(f"missing color keys: {sorted(missing)}")
for name, value in colors.items():
    if not isinstance(value, int) or not 0 <= value <= 255:
        raise SystemExit(f"bad color index for {name}: {value!r}")
print(f"toml ok: {len(colors)} colors")
PY

for file in \
  "${ROOT_DIR}/colors.bash" \
  "${ROOT_DIR}/scripts/swatch.sh" \
  "${ROOT_DIR}/scripts/validate.sh" \
  "${ROOT_DIR}/tests/run.sh"
do
  [[ -f "$file" ]] || fail "missing $file"
  bash -n "$file" || fail "syntax error in $file"
done

printf 'shell syntax ok\n'
