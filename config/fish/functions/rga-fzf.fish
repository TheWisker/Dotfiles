function rga-fzf --wraps='rga' --description 'use rga interactively via fzf'
    set -l query ''
    set -l rg_prefix 'rga --files-with-matches'
    if test (count $argv) -gt 1
        set rg_prefix "$rg_prefix $argv[1..-2]"
        set query "$argv[-1]"
    else if test (count $argv) -eq 1
        set query "$argv[1]"
    end
    set -l file (
        FZF_DEFAULT_COMMAND="$rg_prefix '$query'" \
        fzf --sort \
            --preview='test ! -z {} && \
                rga --pretty --context 5 {q} {}' \
            --disabled -q "$query" \
            --bind "change:reload:$rg_prefix {q}" \
            --preview-window='50%:wrap'
    ) && \
    echo "opening $file" && \
    xdg-open "$file"
end
