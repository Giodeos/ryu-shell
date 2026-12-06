#!/usr/bin/env bash
# Ryu 4.22 · Aplica el esquema de colores "Ryu" a las ventanas de KDE.
# Plasma ignora el cambio si el esquema ya está en uso: se pasa por BreezeDark y se vuelve a Ryu.

# Una sola ejecución a la vez
exec 9>"${XDG_RUNTIME_DIR:-/tmp}/ryu-esquema-kde.lock"
flock -n 9 || exit 0

plasma-apply-colorscheme BreezeDark >/dev/null 2>&1
plasma-apply-colorscheme Ryu >/dev/null 2>&1
