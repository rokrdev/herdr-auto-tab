.PHONY: test lint check

test:
	bats test

lint:
	bash -n bin/rename lib/name.sh lib/lock.sh shell/hook.bash test/stubs/herdr
	zsh -n shell/hook.zsh
	@if command -v fish >/dev/null 2>&1; then fish -n shell/hook.fish scripts/install-fish-hook.fish; fi
	@if command -v shellcheck >/dev/null 2>&1; then shellcheck --shell=bash bin/rename lib/name.sh lib/lock.sh shell/hook.bash test/stubs/herdr; else echo "shellcheck not installed; skipped"; fi

check: lint test
