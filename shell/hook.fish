# Source from config.fish. Herdr provides HERDR_TAB_ID inside a managed pane.
set -g _hpp_rename (dirname (dirname (status current-filename)))/bin/rename
set -g _hpp_catchup_prompts 0

# Shared rename: resolves the tab, no-ops when already named, honours the
# manual-rename lock. Only acts when the env and binary are present, so the
# handlers below can be registered unconditionally and bail at fire time.
function _hpp_maybe_rename
    set -l program $argv[1]
    test -n "$HERDR_TAB_ID"; or return
    test -x "$_hpp_rename"; or return
    test -n "$program"; or return
    command "$_hpp_rename" "$program" >/dev/null 2>&1 &
    disown 2>/dev/null
end

function _hpp_fish_preexec --on-event fish_preexec
    set -l program (string split -m 1 ' ' -- $argv[1])[1]
    _hpp_maybe_rename "$program"
end

# Is the tab label still a herdr default (no program suffix yet)? Defaults are
# an empty label, a bare number, or exactly the project/prefix basename.
function _hpp_is_default_label
    set -l label $argv[1]
    if test -z "$label"
        return 0
    end
    if string match -qr '^[0-9]+$' -- "$label"
        return 0
    end
    set -l root (command git -C "$PWD" rev-parse --show-toplevel 2>/dev/null); or set root "$PWD"
    test "$label" = (basename "$root")
end

# First-tab catch-up. A workspace's root pane can come up before the hook's
# env settles, or its initial program can be launched outside the interactive
# preexec path, so it may never trigger fish_preexec and sits on a bare
# default label. Over the first few prompts, while the tab is still a default,
# attempt a rename from the foreground job, or the shell itself when idle.
# Retrying covers the race where herdr commits the default label just after
# the first prompt fires.
function _hpp_fish_prompt --on-event fish_prompt
    test -n "$HERDR_TAB_ID"; or return
    set -g _hpp_catchup_prompts (math $_hpp_catchup_prompts + 1)
    if test $_hpp_catchup_prompts -gt 4
        set -e _hpp_catchup_prompts
        return
    end

    set -l label (command herdr tab list 2>/dev/null | command jq -r --arg t "$HERDR_TAB_ID" '.result.tabs[]? | select(.tab_id == $t) | .label // empty' 2>/dev/null | head -n 1)
    if _hpp_is_default_label "$label"
        # A prompt only renders when the shell is idle, so there is no
        # foreground job to name it by: name it for the shell itself.
        _hpp_maybe_rename fish
    else
        set -e _hpp_catchup_prompts
    end
end
