# Source from config.fish. Herdr provides HERDR_TAB_ID inside a managed pane.
set -g _hpp_rename (dirname (dirname (status current-filename)))/bin/rename

if test -n "$HERDR_TAB_ID"; and test -x "$_hpp_rename"
    function _hpp_fish_preexec --on-event fish_preexec
        set -l program (string split -m 1 ' ' -- $argv[1])[1]
        test -n "$program"; or return
        command "$_hpp_rename" "$program" >/dev/null 2>&1 &
        disown 2>/dev/null
    end
end
