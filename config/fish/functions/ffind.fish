function ffind --wraps="fd --hidden --follow --color=auto" --description 'alias ffind=fd --hidden --follow --color=auto'
    fd --hidden --follow --color=auto $argv
end
