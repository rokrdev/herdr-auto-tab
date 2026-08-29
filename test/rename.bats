#!/usr/bin/env bats

setup() {
  export HERDR_STUB_LOG="$BATS_TEST_TMPDIR/herdr.log"
  export HERDR_BIN_PATH="$BATS_TEST_DIRNAME/stubs/herdr"
  export HERDR_TAB_ID="tab-123"
  export HERDR_PLUGIN_STATE_DIR="$BATS_TEST_TMPDIR/plugin-state"
  export project_dir="$BATS_TEST_TMPDIR/foo"

  mkdir -p "$project_dir"
  git -C "$project_dir" init --quiet
}

@test "renames_to_project_program" {
  cd "$project_dir"

  run "$BATS_TEST_DIRNAME/../bin/rename" claude

  [ "$status" -eq 0 ]
  grep -Fxq "tab rename tab-123 foo-claude" "$HERDR_STUB_LOG"
}

@test "skips_manually_renamed_tab" {
  cd "$project_dir"
  export HERDR_STUB_TABS='{"result":{"tabs":[{"tab_id":"tab-123","label":"1"}]}}'

  run "$BATS_TEST_DIRNAME/../bin/rename" fish

  [ "$status" -eq 0 ]
  grep -Fxq "tab rename tab-123 foo-fish" "$HERDR_STUB_LOG"

  : >"$HERDR_STUB_LOG"
  export HERDR_STUB_TABS='{"result":{"tabs":[{"tab_id":"tab-123","label":"logs"}]}}'

  run "$BATS_TEST_DIRNAME/../bin/rename" claude

  [ "$status" -eq 0 ]
  ! grep -Fq "tab rename" "$HERDR_STUB_LOG"
}

@test "uses_per_tab_temporary_state_when_plugin_state_is_unset" {
  cd "$project_dir"
  unset HERDR_PLUGIN_STATE_DIR
  export TMPDIR="$BATS_TEST_TMPDIR/runtime"
  mkdir -p "$TMPDIR"
  export HERDR_STUB_TABS='{"result":{"tabs":[{"tab_id":"tab-123","label":"1"}]}}'

  run "$BATS_TEST_DIRNAME/../bin/rename" fish

  [ "$status" -eq 0 ]
  grep -Fxq "tab rename tab-123 foo-fish" "$HERDR_STUB_LOG"

  : >"$HERDR_STUB_LOG"
  export HERDR_STUB_TABS='{"result":{"tabs":[{"tab_id":"tab-123","label":"logs"}]}}'

  run "$BATS_TEST_DIRNAME/../bin/rename" claude

  [ "$status" -eq 0 ]
  ! grep -Fq "tab rename" "$HERDR_STUB_LOG"
}

@test "uses_parent_prefix_when_another_tab_has_a_different_foo_project" {
  local current_project="$BATS_TEST_TMPDIR/projects/foo"
  local other_project="$BATS_TEST_TMPDIR/default/foo"
  mkdir -p "$current_project" "$other_project"
  git -C "$current_project" init --quiet
  git -C "$other_project" init --quiet
  cd "$current_project"
  export HERDR_STUB_TABS='{"result":{"tabs":[{"tab_id":"tab-123","label":"1"}]}}'
  export HERDR_STUB_PANES="{\"result\":{\"panes\":[{\"tab_id\":\"tab-456\",\"cwd\":\"$other_project\"}]}}"

  run "$BATS_TEST_DIRNAME/../bin/rename" claude

  [ "$status" -eq 0 ]
  grep -Fxq "tab rename tab-123 projects-foo-claude" "$HERDR_STUB_LOG"
}
