#!/usr/bin/env bash

# Build a stable tab label from the program that invoked the hook and its cwd.

tab_rename_prefix() {
  local cwd=${1:-$PWD}
  basename "$cwd"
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
