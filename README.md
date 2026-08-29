# Herdr Project-Program Rename

This Herdr plugin names a tab as `{project}-{program}` — for example,
`foo-claude`. The project is the nearest Git-root basename, with the current
directory basename used outside a repository. A hand-renamed tab is left alone
for the current plugin state session.

## Install

Link the checkout while developing, then source the hook matching your shell.
Herdr injects the tab context when the shell is running inside a Herdr pane.

```sh
herdr plugin link /path/to/herdr-auto-tab
```

Add one line after prompt or history tooling:

```sh
# ~/.bashrc
source /path/to/herdr-auto-tab/shell/hook.bash
```

```zsh
# ~/.zshrc
source /path/to/herdr-auto-tab/shell/hook.zsh
```

```fish
# ~/.config/fish/config.fish
source /path/to/herdr-auto-tab/shell/hook.fish
```

The Bash hook does not replace an existing `DEBUG` trap; use a preexec framework
if another shell integration already owns that trap.

## Requirements

- Herdr 0.7.0 or later
- Bash and `jq`
- fish or zsh only when using the matching hook
