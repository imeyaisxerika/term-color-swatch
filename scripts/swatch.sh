#!/usr/bin/env bash
# shellcheck shell=bash
set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=../colors.bash
source "${SCRIPT_DIR}/../colors.bash"

usage() {
  cat <<'USAGE'
Usage: swatch.sh [--config PATH] [--columns N] [--no-color]

Print the terminal color palette from colors.toml.
Set NO_COLOR=1 to disable ANSI output.
USAGE
}

columns="${TC_COLUMNS:-4}"
no_color="${NO_COLOR:+1}"
no_color="${no_color:-0}"

while (($#)); do
  case "$1" in
    --config)
      if [[ $# -lt 2 ]]; then
        printf 'missing value for --config\n' >&2
        exit 2
      fi
      TC_CONFIG="$2"
      shift 2
      ;;
    --columns)
      if [[ $# -lt 2 ]]; then
        printf 'missing value for --columns\n' >&2
        exit 2
      fi
      columns="$2"
      shift 2
      ;;
    --no-color)
      no_color=1
      shift
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      printf 'unknown option: %s\n' "$1" >&2
      exit 2
      ;;
  esac
done

if [[ ! "$columns" =~ ^[0-9]+$ ]] || (( columns < 1 || columns > 8 )); then
  printf 'columns must be between 1 and 8\n' >&2
  exit 2
fi

if [[ ! -f "$TC_CONFIG" ]]; then
  printf 'config not found: %s\n' "$TC_CONFIG" >&2
  exit 1
fi

if (( no_color )); then
  TC_NO_COLOR=1
fi

tc_show_palette "$columns"
tc_demo_payload
