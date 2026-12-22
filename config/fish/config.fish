# <=============================>

#   ███████╗██╗███████╗██╗  ██╗
#   ██╔════╝██║██╔════╝██║  ██║
#   █████╗  ██║███████╗███████║
#   ██╔══╝  ██║╚════██║██╔══██║
#   ██║     ██║███████║██║  ██║
#   ╚═╝     ╚═╝╚══════╝╚═╝  ╚═╝

# <=============================>
#       @Author: TheWisker
# <=============================>

# Shadow greeting
set fish_greeting

# Usual environment variables (mirrors environment.d/env.conf without subprocess checks)
set -qx PAGER; or set -x PAGER /usr/bin/bat
set -qx SHELL; or set -x SHELL /usr/bin/fish
set -qx EDITOR; or set -x EDITOR /usr/bin/micro
set -qx BROWSER; or set -x BROWSER /usr/bin/firefox
set -qx GTK_THEME; or set -x GTK_THEME "Orchis"
set -qx QT_STYLE_OVERRIDE; or set -x QT_STYLE_OVERRIDE "kvantum"
set -qx MICRO_TRUECOLOR; or set -x MICRO_TRUECOLOR 1

# Add ~/.local/bin to PATH
if test -d ~/.local/bin
    if not contains -- ~/.local/bin $PATH
        set -p PATH ~/.local/bin
    end
end

# Zoxide cd if session is interactive (cached by binary mtime)
if status --is-interactive && type -q zoxide
    # Print matched directory before cd
    set -gx _ZO_ECHO 1
    set -l _zoxide_bin (command -s zoxide)
    set -l _zoxide_cache ~/.cache/fish/zoxide.fish
    if not test -f $_zoxide_cache; or test $_zoxide_bin -nt $_zoxide_cache
        mkdir -p ~/.cache/fish
        zoxide init --cmd cd --hook pwd fish > $_zoxide_cache
    end
    source $_zoxide_cache
end

# Starship prompt if session is interactive (cached by binary mtime)
if status --is-interactive && test -x /usr/bin/starship
    # Disable usual prompt
    set VIRTUAL_ENV_DISABLE_PROMPT 1
    set -l _starship_cache ~/.cache/fish/starship.fish
    if not test -f $_starship_cache; or test /usr/bin/starship -nt $_starship_cache
        mkdir -p ~/.cache/fish
        /usr/bin/starship init fish --print-full-init > $_starship_cache
    end
    source $_starship_cache
end

# Sponge configuration
if status --is-interactive
    # Do not purge last 5 history entries
    set sponge_delay 5
    # Purge history only on exit
    set sponge_purge_only_on_exit true
end

# Atuin configuration (cached by binary mtime)
if status --is-interactive && type -q atuin
    set -l _atuin_bin (command -s atuin)
    set -l _atuin_hex_cache ~/.cache/fish/atuin-hex.fish
    set -l _atuin_cache ~/.cache/fish/atuin.fish
    if not test -f $_atuin_hex_cache; or test $_atuin_bin -nt $_atuin_hex_cache
        mkdir -p ~/.cache/fish
        atuin hex init fish > $_atuin_hex_cache
    end
    source $_atuin_hex_cache
    # Init atuin without bindings
    if not test -f $_atuin_cache; or test $_atuin_bin -nt $_atuin_cache
        mkdir -p ~/.cache/fish
        atuin init fish --disable-ctrl-r --disable-up-arrow > $_atuin_cache
    end
    source $_atuin_cache
    # Set custom keybinding to launch atuin
    bind alt-a _atuin_search
end

# Fzf configuration
if status --is-interactive && type -q fzf && type -q fd && type -q eza && type -q bat
    # Show hiddden files
    set -x fzf_fd_opts --hidden
    # Use delta as diff highlighter
    set -x fzf_diff_highlighter delta --paging=never --width=20
    # Set date formatting for history
    set -x fzf_history_time_format %Y-%m-%d %H:%M
    # Use eza to preview directories
    set -x fzf_preview_dir_cmd eza --all --group-directories-first --sort=filename --hyperlink --icons=always --color=always --long --header --no-time --git --git-repos --total-size
    # Change bindings
    fzf_configure_bindings --directory=\ef --history=\eh --variables=\ev --processes=\ep --git_status=\eg --git_log=\el
end

# Run initialization script once in an interactive session
if status --is-interactive; and not test -f ~/.config/dsktponce.flag; and test -f ~/.config/desktop.once
    bash ~/.config/desktop.once
end

# Run fastfetch if session is interactive
if status --is-interactive && type -q fastfetch && test -n "$fastfetch"
    fastfetch
    set --erase fastfetch
end
