#!/usr/bin/env bash

# Build a stable tab label from the program that invoked the hook and its cwd.

tab_rename_root() {
  local cwd=${1:-$PWD}
  local git_root

  if git_root=$(git -C "$cwd" rev-parse --show-toplevel 2>/dev/null); then
    printf '%s\n' "$git_root"
  else
    printf '%s\n' "$cwd"
  fi
}

tab_rename_prefix() {
  basename "$(tab_rename_root "${1:-$PWD}")"
}

tab_rename_disambiguated_prefix() {
  local root
  local parent

  root=$(tab_rename_root "${1:-$PWD}")
  parent=$(basename "$(dirname "$root")")
  printf '%s-%s\n' "$parent" "$(basename "$root")"
}

tab_rename_program() {
  basename "$1"
}

tab_rename_name() {
  local program=$1
  local cwd=${2:-$PWD}
  local prefix=${3:-$(tab_rename_prefix "$cwd")}

  printf '%s-%s\n' "$prefix" "$(tab_rename_program "$program")"
}
