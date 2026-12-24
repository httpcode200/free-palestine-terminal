# Full start screen when the window is big enough, a plain list when it is not.
function fastfetch --wraps fastfetch
    set -l dir (set -q XDG_CONFIG_HOME; and echo $XDG_CONFIG_HOME; or echo ~/.config)/fastfetch
    if test (count $argv) -eq 0; and test "$COLUMNS" -lt 150 -o "$LINES" -lt 40; and test -f $dir/small.jsonc
        command fastfetch -c $dir/small.jsonc
    else
        command fastfetch $argv
    end
end
