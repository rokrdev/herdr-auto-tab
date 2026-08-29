# Herdr Project-Program Rename

Automatically name Herdr terminal tabs as `{project}-{program}`.

![Supported platforms](https://img.shields.io/badge/platform-macOS%20%7C%20Linux-informational)
![Shells](https://img.shields.io/badge/shell-fish%20%7C%20zsh%20%7C%20Bash-blue)

For example, a `claude` process in `~/projects/foo` becomes `foo-claude`.
The project prefix stays stable below the repository root, so `~/projects/foo/src`
still becomes `foo-*`.

## Features

- Names tabs from the nearest Git-root basename and foreground command.
- Disambiguates same-named projects in different paths with the parent directory.
- Falls back to the current-directory basename outside a Git repository.
- Supports fish, zsh, and Bash on macOS and Linux.
- Leaves a tab alone after the user manually renames it for the active session.
- Has no configuration format or long-running process.

## Requirements

- Herdr 0.7.0 or later
- Bash, `jq`, and Git
- fish, zsh, or Bash for the shell integration you choose

On macOS:

```sh
brew install jq bats-core fish
```

`bats-core` is only needed for development and testing.

## Install from GitHub

Replace `OWNER/REPO` with the published repository, then install and enable the
plugin through Herdr:

```sh
herdr plugin install OWNER/REPO --yes
```

### fish

Install the durable fish configuration drop-in once:

```fish
set -l plugin_root (herdr plugin list --plugin herdr-project-program-rename --json | jq -er '.result.plugins[0].plugin_root')
fish "$plugin_root/scripts/install-fish-hook.fish"
```

Open a new Herdr fish tab, or load it immediately:

```fish
source ~/.config/fish/conf.d/herdr-project-program-rename.fish
```

The drop-in resolves the plugin’s registered location each time a Herdr fish
pane starts, so reinstalling or updating the plugin does not leave a stale path.

### zsh

Add this after prompt or history tooling in `~/.zshrc`:

```zsh
if [[ -n ${HERDR_TAB_ID:-} ]]; then
  _hpp_plugin_root="$(herdr plugin list --plugin herdr-project-program-rename --json | jq -er '.result.plugins[0].plugin_root')"
  [[ -r "$_hpp_plugin_root/shell/hook.zsh" ]] && source "$_hpp_plugin_root/shell/hook.zsh"
  unset _hpp_plugin_root
fi
```

### Bash

Add this after prompt or history tooling in `~/.bashrc`:

```bash
if [[ -n ${HERDR_TAB_ID:-} ]]; then
  _hpp_plugin_root="$(herdr plugin list --plugin herdr-project-program-rename --json | jq -er '.result.plugins[0].plugin_root')"
  [[ -r "$_hpp_plugin_root/shell/hook.bash" ]] && source "$_hpp_plugin_root/shell/hook.bash"
  unset _hpp_plugin_root
fi
```

The Bash hook never overwrites an existing `DEBUG` trap. If another integration
owns that trap, use a Bash preexec framework or choose fish/zsh.

## Local development

Link the checkout instead of installing from GitHub:

```sh
herdr plugin link /path/to/herdr-auto-tab
```

Then use the same shell setup above. For fish, the installer works against a
locally linked plugin too.

Run the full project check:

```sh
make check
```

## Usage

Once the hook is loaded in a Herdr pane, start a terminal command as usual:

```fish
claude  # foo-claude
gitui   # foo-gitui
hx      # foo-hx
```

Manual tab labels win: if you rename `foo-fish` to `logs`, the plugin stops
renaming that tab for the active shell session.

### Same-named projects

When Herdr has different project roots with the same basename open at once, the
plugin adds one parent directory to avoid duplicate labels. For example,
`~/projects/foo` and `~/default/foo` become `projects-foo-*` and
`default-foo-*` respectively. The updated form is applied the next time a
command starts in each affected tab.

The shell hook only sees commands started in that terminal. Opening an app from
Finder or the Dock does not affect the tab name. To name a GUI app launched from
fish, wrap it in a command with the desired name:

```fish
function helix
    open -a Helix $argv
end
```

Running `helix` then names the tab `foo-helix`.

## Troubleshooting

In a Herdr pane, verify the hook has context and is registered:

```fish
echo "HERDR_ENV=$HERDR_ENV  HERDR_TAB_ID=$HERDR_TAB_ID"
functions -q _hpp_fish_preexec; and echo "hook registered"
```

Both `HERDR_ENV=1` and a non-empty tab ID are required. For a direct fish check:

```fish
emit fish_preexec gitui
sleep 0.3
herdr tab list
```

## Contributing and release

See [CONTRIBUTING.md](CONTRIBUTING.md) for local checks. Before the first public
release, choose and add a license, create the GitHub repository, push `main`,
and tag the release:

```sh
gh repo create OWNER/REPO --public --source=. --remote=origin --push
git tag v0.1.0
git push origin v0.1.0
```

GitHub Actions runs `make check` for pushes and pull requests.
