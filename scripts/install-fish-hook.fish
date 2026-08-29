#!/usr/bin/env fish

# Install an owned fish config drop-in that keeps working after plugin updates.
set -l target_dir "$HOME/.config/fish/conf.d"
set -l target "$target_dir/herdr-project-program-rename.fish"

mkdir -p "$target_dir"
printf '%s\n' \
    '# Managed by herdr-project-program-rename.' \
    'if set -q HERDR_TAB_ID; and type -q herdr; and type -q jq' \
    "    set -l _hpp_plugin_root (command herdr plugin list --plugin herdr-project-program-rename --json 2>/dev/null | command jq -r '.result.plugins[0].plugin_root // empty' 2>/dev/null)" \
    '    if test -n "$_hpp_plugin_root"; and test -r "$_hpp_plugin_root/shell/hook.fish"' \
    '        source "$_hpp_plugin_root/shell/hook.fish"' \
    '    end' \
    '    set -e _hpp_plugin_root' \
    'end' >"$target"

echo "Installed $target"
echo "Open a new Herdr fish tab, or run: source $target"
