#!/usr/bin/env bats

setup() {
  export HERDR_STUB_LOG="$BATS_TEST_TMPDIR/herdr.log"
  export HERDR_BIN_PATH="$BATS_TEST_DIRNAME/stubs/herdr"
  export HERDR_TAB_ID="tab-123"
  export project_dir="$BATS_TEST_TMPDIR/foo"

  mkdir -p "$project_dir"
  git -C "$project_dir" init --quiet
}

@test "renames_to_project_program" {
  cd "$project_dir"

  run "$BATS_TEST_DIRNAME/../bin/rename" claude

  [ "$status" -eq 0 ]
  [ "$(<"$HERDR_STUB_LOG")" = "tab rename tab-123 foo-claude" ]
}
