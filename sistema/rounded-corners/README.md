# Rounded Corners (KWin)

Efecto de KWin que redondea las esquinas de las ventanas y les pone borde.
Código: https://github.com/matinlotfali/KDE-Rounded-Corners

## Por qué se compila

KWin solo carga efectos compilados para su versión exacta.
El paquete de CachyOS (`kwin-effect-rounded-corners`) a veces llega tarde
tras una actualización de KWin y el efecto deja de cargar.

## Archivos

| Archivo | Destino | Función |
|---|---|---|
| `ryu-corners-rebuild` | `/usr/local/bin/` | Recompila e instala el efecto |
| `ryu-corners.hook` | `/etc/pacman.d/hooks/` | Ejecuta el script cuando pacman actualiza KWin |

Código fuente en: `/opt/KDE-Rounded-Corners`

## Dependencias

```
git cmake extra-cmake-modules base-devel qt6-tools vulkan-headers
```

## Ajustes de Ryu

**Redondeo**
- Radio ventana activa e inactiva: 12
- Desactivar redondeo en mosaico: NO
- Desactivar al maximizar y en pantalla completa: SÍ

**Bordes**
- Desactivar borde en mosaico: NO
- Borde principal activa: 1 px, color de decoración (Resaltado)
- Borde principal inactiva: 1 px, color personalizado negro
- Borde secundario: desactivado

**Desenfoque de KWin (Desenfocar)**
- Fuerza: marca central (medio)
- Ruido: segunda marca
- Saturación: por defecto
