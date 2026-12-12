import QtQuick
import qs.theme

// Ventanas en miniatura de la vista previa de Textos.
// Cada ventana lleva el widget real; se ven solas y cambian con el borrador.
// Para ajustar el tamano de todas: miniScale.
// Fila de arriba: Calendario con Sonido, Red y Sistema pegados a su derecha.
// Fila de abajo: Reproductor, Bluetooth y Volumen.
Column {
    id: root
    spacing: Theme.spacing.md

    // Escala comun de todas las ventanas (0.6 = 60 % del tamano real)
    readonly property real miniScale: 0.6
    // Ancho que da el menu del sistema a sus paginas
    readonly property int menuWidth: 358

    // ---------- Fila de arriba ----------
    Row {
        spacing: Theme.spacing.md

        SettingsMiniWindow {
            title: "Calendario"
            zoom: root.miniScale
            CalendarPage { open: true }
        }

        SettingsMiniWindow {
            title: "Sonido"
            zoom: root.miniScale
            SonidoPage { width: root.menuWidth }
        }

        SettingsMiniWindow {
            title: "Red"
            zoom: root.miniScale
            RedPage { width: root.menuWidth }
        }

        SettingsMiniWindow {
            title: "Sistema"
            zoom: root.miniScale
            SistemaPage { width: root.menuWidth }
        }
    }

    // ---------- Fila de abajo ----------
    Row {
        spacing: Theme.spacing.md

        SettingsMiniWindow {
            title: "Reproductor"
            zoom: root.miniScale
            PlayerPage { open: true }
        }

        SettingsMiniWindow {
            title: "Bluetooth"
            zoom: root.miniScale
            BluetoothPage { width: root.menuWidth }
        }

        SettingsMiniWindow {
            title: "Volumen"
            zoom: root.miniScale
            OsdPage { }
        }
    }
}
