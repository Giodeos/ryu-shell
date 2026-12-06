function ryufetch --description "fastfetch con imagen al azar de la carpeta QHD"
    set -l dir "/mnt/datos/giodeos/Imágenes/QHD 1440p"
    if not test -d "$dir"
        set dir "$HOME/Imágenes/QHD 1440p"
    end
    set -l images (find "$dir" -maxdepth 1 -type f "(" -iname "*.png" -o -iname "*.jpg" -o -iname "*.jpeg" -o -iname "*.webp" ")" 2>/dev/null)
    if test (count $images) -gt 0
        fastfetch --logo (random choice $images) --logo-type kitty $argv
    else
        fastfetch $argv
    end
end
