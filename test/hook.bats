#!/usr/bin/env bats

setup() {
  export HERDR_STUB_LOG="$BATS_TEST_TMPDIR/herdr.log"
  export HERDR_BIN_PATH="$BATS_TEST_DIRNAME/stubs/herdr"
  export HERDR_PLUGIN_STATE_DIR="$BATS_TEST_TMPDIR/plugin-state"
  export HERDR_TAB_ID="tab-123"
  export project_dir="$BATS_TEST_TMPDIR/foo"

  mkdir -p "$project_dir"
  git -C "$project_dir" init --quiet
}

@test "bash_hook_renames_on_command" {
  cd "$project_dir"

  run bash --noprofile --norc -c 'source "$1"; printf "started\\n"; sleep 0.1' _ \
    "$BATS_TEST_DIRNAME/../shell/hook.bash"

  [ "$status" -eq 0 ]
  grep -Fxq "tab rename tab-123 foo-printf" "$HERDR_STUB_LOG"
}

@test "fish_hook_registers_preexec" {
  command -v fish >/dev/null 2>&1 || skip "fish is not installed"

  run fish -c 'source $argv[1]; functions -q _hpp_fish_preexec' \
    "$BATS_TEST_DIRNAME/../shell/hook.fish"

  [ "$status" -eq 0 ]
}

@test "zsh_hook_registers_preexec" {
  command -v zsh >/dev/null 2>&1 || skip "zsh is not installed"

  run zsh -fc 'source "$1"; (( $+functions[_hpp_zsh_preexec] ))' _ \
    "$BATS_TEST_DIRNAME/../shell/hook.zsh"

  [ "$status" -eq 0 ]
}
