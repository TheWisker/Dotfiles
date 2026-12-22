function history --description "show fish history with timestamps"
    builtin history --show-time='%F %T ' $argv
end
