#!/usr/bin/env bash
# shellcheck shell=bash
# Terminal color helpers. Source this file from .bashrc or a script.

TC_ROOT="${TC_ROOT:-$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)}"
TC_CONFIG="${TC_CONFIG:-${TC_ROOT}/colors.toml}"

tc_read_color() {
  local key="$1"
  awk -v key="$key" '
    /^\[/ { in_colors = ($0 == "[colors]"); next }
    in_colors && $1 == key {
      value = $3
      gsub(/[^0-9]/, "", value)
      print value
      exit
    }
  ' "$TC_CONFIG"
}

tc_ansi() {
  local key="$1"
  local code
  code="$(tc_read_color "$key")"
  if [[ ! "$code" =~ ^[0-9]+$ ]] || (( code < 0 || code > 255 )); then
    code=245
  fi
  printf '\033[38;5;%sm' "$code"
}

tc_reset() {
  printf '\033[0m'
}

tc_paint() {
  local key="$1"
  shift
  local text="$*"
  if [[ "${TC_NO_COLOR:-0}" == "1" ]]; then
    printf '%s' "$text"
  else
    printf '%s%s%s' "$(tc_ansi "$key")" "$text" "$(tc_reset)"
  fi
}

tc_show_palette() {
  local columns="${1:-4}"
  local names=(prompt command path success warning error muted accent)
  local name code cell row=""
  local count=0

  if [[ ! "$columns" =~ ^[0-9]+$ ]] || (( columns < 1 )); then
    columns=4
  fi

  for name in "${names[@]}"; do
    code="$(tc_read_color "$name")"
    cell="$(printf '%-8s %3s %s' "$name" "${code:-?}" "$(tc_paint "$name" '####')")"
    row+="${cell}  "
    count=$((count + 1))
    if (( count % columns == 0 )); then
      printf '%s\n' "$row"
      row=""
    fi
  done

  if [[ -n "$row" ]]; then
    printf '%s\n' "$row"
  fi
}

tc_demo_payload() {
  printf '%s %s\n' "$(tc_paint prompt 'POST')" "$(tc_paint path '/hooks/github')"
  printf '  %s %s\n' "$(tc_paint muted 'event:')" "$(tc_paint accent 'pull_request')"
  printf '  %s %s\n' "$(tc_paint muted 'action:')" "$(tc_paint success 'opened')"
}
