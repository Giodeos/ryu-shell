#!/usr/bin/env bash
# Ryu 4.22b · Aplica el esquema de colores a las ventanas de KDE.
# Plasma ignora el cambio si el esquema ya está en uso: se alterna entre "Ryu" y "RyuAlt"
# (matugen escribe los dos con los mismos colores), sin pasar por BreezeDark.

# Una sola ejecución a la vez
exec 9>"${XDG_RUNTIME_DIR:-/tmp}/ryu-esquema-kde.lock"
flock -n 9 || exit 0

# Si el esquema activo es Ryu pasa a RyuAlt; en cualquier otro caso pasa a Ryu
actual=$(kreadconfig6 --file kdeglobals --group General --key ColorScheme)
if [ "$actual" = "Ryu" ]; then
    nuevo=RyuAlt
else
    nuevo=Ryu
fi
plasma-apply-colorscheme "$nuevo" >/dev/null 2>&1
