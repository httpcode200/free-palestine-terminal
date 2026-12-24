function fish_prompt
    set -l st $status
    echo
    if contains -- --final-rendering $argv
        set_color 6b5f4b; echo -n '❯ '; set_color normal; return
    end
    set -l p (prompt_pwd --full-length-dirs 3)
    set -l b (command git branch --show-current 2>/dev/null)
    set -l info $p
    test -n "$b"; and set info "$p  󰘬 $b"
    set -l n (math max 0, $COLUMNS - (string length --visible -- $info) - 6)
    set_color cdb78e; echo -n '── '
    set_color 205933; echo -n $info
    set_color cdb78e; echo ' '(string repeat -n $n ─)
    if test $st -eq 0; set_color -o 205933; else; set_color -o b92c0c; end
    echo -n '❯ '; set_color normal
end
