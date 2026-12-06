#!/usr/bin/env bash
# Ryu 4.22 · Ejecuta matugen con respaldo de índice.
# Uso: ryu-matugen.sh IMAGEN ESQUEMA INDICE
# Si la imagen tiene menos colores que el índice pedido, baja de uno en uno hasta que funcione.

IMG="$1"
SCHEME="$2"
INDEX="$3"

while [ "$INDEX" -ge 0 ]; do
    if matugen image "$IMG" -t "scheme-$SCHEME" -m dark --source-color-index "$INDEX" 2>/dev/null; then
        exit 0
    fi
    INDEX=$((INDEX - 1))
done

echo "ryu-matugen: matugen falló con la imagen $IMG" >&2
exit 1
