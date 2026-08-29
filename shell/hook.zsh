# Source from .zshrc. Herdr provides HERDR_TAB_ID inside a managed pane.
_hpp_hook_source="${(%):-%N}"
_hpp_rename="${_hpp_hook_source:A:h:h}/bin/rename"
unset _hpp_hook_source

if [[ -n ${HERDR_TAB_ID:-} && -x $_hpp_rename && -z ${_hpp_zsh_hook_installed:-} ]]; then
  _hpp_zsh_hook_installed=1

  _hpp_zsh_preexec() {
    local program="${1%%[[:space:]]*}"
    [[ -n $program ]] || return 0
    ("$_hpp_rename" "$program" >/dev/null 2>&1 &)
  }

  autoload -Uz add-zsh-hook
  add-zsh-hook preexec _hpp_zsh_preexec
fi
