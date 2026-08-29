#!/usr/bin/env bash

# Build a stable tab label from the program that invoked the hook and its cwd.

tab_rename_prefix() {
  local cwd=${1:-$PWD}
  local git_root

  if git_root=$(git -C "$cwd" rev-parse --show-toplevel 2>/dev/null); then
    basename "$git_root"
  else
    basename "$cwd"
  fi
}

tab_rename_program() {
  local program=$1
  basename "$program"
}

tab_rename_name() {
  local program=$1
  local cwd=${2:-$PWD}

  printf '%s-%s\n' "$(tab_rename_prefix "$cwd")" "$(tab_rename_program "$program")"
}
