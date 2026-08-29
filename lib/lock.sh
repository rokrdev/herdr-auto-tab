#!/usr/bin/env bash

# Keep plugin-owned rename state under Herdr's per-plugin state directory.

lock_state_dir() {
  [[ -n ${HERDR_PLUGIN_STATE_DIR:-} ]] || return 1
  printf '%s\n' "$HERDR_PLUGIN_STATE_DIR"
}

lock_tab_key() {
  printf '%s' "$1" | tr '/' '_'
}

lock_path() {
  local category=$1
  local tab_id=$2
  local state_dir

  state_dir=$(lock_state_dir) || return 1
  printf '%s/%s/%s\n' "$state_dir" "$category" "$(lock_tab_key "$tab_id")"
}

lock_is_locked() {
  local path
  path=$(lock_path locks "$1") || return 1
  [[ -f $path ]]
}

lock_tab() {
  local path
  path=$(lock_path locks "$1") || return 0
  mkdir -p "$(dirname "$path")"
  : >"$path"
}

lock_last_set_name() {
  local path
  path=$(lock_path last-set "$1") || return 1
  [[ -f $path ]] || return 1
  cat "$path"
}

lock_record_last_set_name() {
  local tab_id=$1
  local label=$2
  local path

  path=$(lock_path last-set "$tab_id") || return 0
  mkdir -p "$(dirname "$path")"
  printf '%s\n' "$label" >"$path"
}
