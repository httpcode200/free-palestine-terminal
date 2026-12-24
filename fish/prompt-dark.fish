function fish_prompt
    set -l st $status
    echo
    if contains -- --final-rendering $argv
        set_color 8fa592; echo -n '❯ '; set_color normal; return
    end
    set -l p (prompt_pwd --full-length-dirs 3)
    set -l b (command git branch --show-current 2>/dev/null)
    set -l info $p
    test -n "$b"; and set info "$p  󰘬 $b"
    set -l n (math max 0, $COLUMNS - (string length --visible -- $info) - 6)
    set_color 2c4a38; echo -n '── '
    set_color 62c088; echo -n $info
    set_color 2c4a38; echo ' '(string repeat -n $n ─)
    if test $st -eq 0; set_color -o 62c088; else; set_color -o f4704f; end
    echo -n '❯ '; set_color normal
end
