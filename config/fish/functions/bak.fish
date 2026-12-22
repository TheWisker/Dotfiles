function bak --argument filename --description "copy file or folder to filename.bak"
    if test -z "$filename"
        echo "Usage: bak <file_or_dir>" >&2
        return 1
    end
    set -l clean (string trim -r -c / -- "$filename")
    cp -r -- "$clean" "$clean.bak"
end
