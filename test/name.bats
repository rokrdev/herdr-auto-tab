#!/usr/bin/env bats

setup() {
  # shellcheck source=../lib/name.sh
  source "$BATS_TEST_DIRNAME/../lib/name.sh"
}

@test "uses_git_root_not_cwd" {
  local project_dir="$BATS_TEST_TMPDIR/foo"
  mkdir -p "$project_dir/src"
  git -C "$project_dir" init --quiet

  run tab_rename_prefix "$project_dir/src"

  [ "$status" -eq 0 ]
  [ "$output" = "foo" ]
}

@test "falls_back_to_cwd_outside_git" {
  local scratch_dir="$BATS_TEST_TMPDIR/scratch"
  mkdir -p "$scratch_dir"

  run tab_rename_prefix "$scratch_dir"

  [ "$status" -eq 0 ]
  [ "$output" = "scratch" ]
}

@test "uses_parent_and_project_for_a_disambiguated_prefix" {
  local project_dir="$BATS_TEST_TMPDIR/projects/foo"
  mkdir -p "$project_dir"
  git -C "$project_dir" init --quiet

  run tab_rename_disambiguated_prefix "$project_dir"

  [ "$status" -eq 0 ]
  [ "$output" = "projects-foo" ]
}
