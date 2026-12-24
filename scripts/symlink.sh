#!/bin/bash
# <===========================================================>

#   ███████╗██╗   ██╗███╗   ███╗██╗     ██╗███╗   ██╗██╗  ██╗
#   ██╔════╝╚██╗ ██╔╝████╗ ████║██║     ██║████╗  ██║██║ ██╔╝
#   ███████╗ ╚████╔╝ ██╔████╔██║██║     ██║██╔██╗ ██║█████╔╝
#   ╚════██║  ╚██╔╝  ██║╚██╔╝██║██║     ██║██║╚██╗██║██╔═██╗
#   ███████║   ██║   ██║ ╚═╝ ██║███████╗██║██║ ╚████║██║  ██╗
#   ╚══════╝   ╚═╝   ╚═╝     ╚═╝╚══════╝╚═╝╚═╝  ╚═══╝╚═╝  ╚═╝

# <===========================================================>
#                      @Author: TheWisker
# <===========================================================>
#                Symlink dotfiles to ~/.config
#                             or
#           Copy gityank config to /etc/skel/.config
# <===========================================================>
#  [Variables] Paths:
# <===========================================================>
SRC_PATH="$(cd "$(dirname "$0")/../config" && pwd)"
DST_PATH_USR="${HOME}/.config"
DST_PATH_SYS='/etc/skel/.config'
HOST="$(tr -d '[:space:]' < /etc/hostname 2>/dev/null || uname -n)"
# Runtime-mutated configs copied (overwritten) instead of symlinked
COPY_FILES=(
    "fish/fish_variables"
    "Thunar/accels.scm"
    "mimeapps.list"
    "git/config"
)
# <===========================================================>
MODE="$1"
# <===========================================================>
#  [Functional] Symlink:
# <===========================================================>
#  Copy file from source to destination
# <===========================================================>
copy() {
    local src="$1" dest="$2"
    local destdir="$(dirname "$dest")"
    # Prefer host-specific override if present
    [[ -f "${src}@${HOST}" ]] && src="${src}@${HOST}"
    # Check if source file exists
    [[ -f "$src" ]] || { echo "Source file '${src}' does not exist!"; return 1; }
    # Create destination directory if it doesn't exist
    [[ -d "$destdir" ]] || { echo "Creating directory '${destdir}'..."; sudo mkdir -p "$destdir"; }
    echo "Copying '${src}' to '${dest}'..."
    sudo cp "${src}" "${dest}"
    [[ -n "${3:-}" ]] && sudo chmod "$3" "${dest}"
}
# <===========================================================>
#  Link files from source to destination
# <===========================================================>
link_files() {
    local src="$1" dest="$2"
    # Check if source directory exists
    [[ -d "$src" ]] || { echo "Source directory '${src}' does not exist!"; return 1; }
    # Create destination directory if it doesn't exist
    [[ -d "$dest" ]] || { echo "Creating directory '${dest}'..."; mkdir -p "$dest"; }
    echo "Symlinking dotfiles to '${dest}'..."
    # Collect winning source per destination path (@<host> overrides shared base)
    local -A selected=()
    while IFS= read -r -d '' file; do
        # Determine the relative path to file
        local relative="${file#$src/}"
        local base="$(basename "$relative")"
        local dir="$(dirname "$relative")"
        local target_rel="$relative"
        local override=0
        # Handle @<host> suffix overrides (skip files targeting other hosts)
        if [[ "$base" =~ ^(.+)@([^/@]+)$ ]]; then
            local file_stem="${BASH_REMATCH[1]}"
            local file_host="${BASH_REMATCH[2]}"
            [[ "$file_host" == "$HOST" ]] || continue
            [[ "$dir" == "." ]] && target_rel="$file_stem" || target_rel="${dir}/${file_stem}"
            override=1
        fi
        # Prefer host-specific override over shared base regardless of find order
        if [[ -z "${selected[$target_rel]:-}" || $override -eq 1 ]]; then
            selected["$target_rel"]="$file"
        fi
    done < <(find "$src" -type f -print0)
    # Symlink or copy selected files to destination
    local relative file target
    for relative in "${!selected[@]}"; do
        file="${selected[$relative]}"
        target="${dest}/${relative}"
        # Validate shebang and grant execution to text script files
        case "$relative" in
            *.png|*.jpg|*.jpeg|*.webp|*.svg|*.ttf|*.otf|*.woff2|*.ico|*.icns|*.pdf) ;;
            *)
                read -r line < "$file"
                [[ $line =~ ^#!.*(ba|da)?sh ]] && chmod +x "$file"
                ;;
        esac
        # Create the necessary directories in destination
        mkdir -p "$(dirname "$target")"
        # Copy runtime-mutated files (replacing any prior symlink); symlink everything else
        local copy_match=0 item
        for item in "${COPY_FILES[@]}"; do
            [[ "$relative" == "$item" ]] && { copy_match=1; break; }
        done
        if (( copy_match == 1 )); then
            echo -n "> Copying '${relative}'... "
            [[ -L "$target" ]] && rm -f "$target"
            cp -f "$file" "$target" && echo "[OK]" || echo "[FAIL]"
        else
            echo -n "> Linking '${relative}'... "
            ln -sf "$file" "$target" && echo "[OK]" || echo "[FAIL]"
        fi
    done
    # Delete broken symlinks targetting files in our source
    find "$dest" -type l -lname "${src}/*" -xtype l -delete -print | while IFS= read -r del; do
        echo "> Deleted '${del}'"
    done
}
# <===========================================================>
#  [Sequential] Symlink:
# <===========================================================>
#  Link dotfiles
# <===========================================================>
case "$MODE" in
    system)
        copy "${SRC_PATH}/gityank.conf" "${DST_PATH_SYS}/gityank.conf" 644
        copy "${SRC_PATH}/desktop.once" "${DST_PATH_SYS}/desktop.once" 755
        copy "${SRC_PATH}/fish/config.fish" "${DST_PATH_SYS}/fish/config.fish" 644
        ;;
    user) link_files "$SRC_PATH" "$DST_PATH_USR";;
    *) echo "Usage: ${0} {system|user}"; exit 1;;
esac
# <===========================================================>
echo 'Operation finished successfully!'
# <===========================================================>
exit 0
# <===========================================================>