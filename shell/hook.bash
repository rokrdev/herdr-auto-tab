#!/usr/bin/env bash

# Source after prompt/history tools. The hook leaves an existing DEBUG trap alone.
_hpp_root=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." 2>/dev/null && pwd)
_hpp_rename="$_hpp_root/bin/rename"

if [[ -n ${HERDR_TAB_ID:-} && -x $_hpp_rename && -z ${_hpp_bash_hook_installed:-} ]]; then
  _hpp_bash_hook_installed=1

  _hpp_bash_preexec() {
    local command_line=$1
    local program=${command_line%%[[:space:]]*}

    [[ -n $program ]] || return 0
    ("$_hpp_rename" "$program" >/dev/null 2>&1 &)
  }

  if [[ -z $(trap -p DEBUG 2>/dev/null) ]]; then
    trap '_hpp_bash_preexec "$BASH_COMMAND"' DEBUG
  fi
fi
