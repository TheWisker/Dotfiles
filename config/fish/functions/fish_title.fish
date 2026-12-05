function fish_title
    set -l cmd (status current-command)
    echo -- "$cmd@"(prompt_pwd -d 1 -D 1)
end
