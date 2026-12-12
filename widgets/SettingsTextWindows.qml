import QtQuick
import Quickshell.Services.Notifications
import qs.theme

// Ventanas en miniatura de la vista previa de Textos.
// Cada ventana lleva el widget real; se ven solas y cambian con el borrador.
// Para ajustar el tamano de todas: miniScale.
// Fila de arriba: Calendario con Sonido, Red y Sistema.
// Fila del medio: columna Reproductor + Notificacion, Bluetooth y Volumen.
// Fila de abajo: Lanzador (cuadricula con los datos reales).
Column {
    id: root
    spacing: Theme.spacing.md

    // Escala comun de todas las ventanas (0.6 = 60 % del tamano real)
    readonly property real miniScale: 0.6
    // Ancho que da el menu del sistema a sus paginas
    readonly property int menuWidth: 358

    // Notificacion de ejemplo (misma forma que una Notification de Quickshell)
    QtObject {
        id: sampleNotif
        property string appName: "Ryu Shell"
        property string appIcon: ""
        property string image: ""
        property string summary: "Así se ven las notificaciones"
        property string body: "Texto de <b>ejemplo</b> para probar la fuente, el tamaño y el espaciado."
        property int urgency: NotificationUrgency.Normal
        property bool resident: false
        property var actions: [
            { identifier: "default", text: "Abrir", invoke: function () {} },
            { identifier: "reply", text: "Responder", invoke: function () {} },
            { identifier: "later", text: "Más tarde", invoke: function () {} }
        ]
        function dismiss() {}
        function expire() {}
    }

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

    // ---------- Fila del medio ----------
    Row {
        spacing: Theme.spacing.md

        Column {
            spacing: Theme.spacing.md

            SettingsMiniWindow {
                title: "Reproductor"
                zoom: root.miniScale
                PlayerPage { open: true }
            }

            SettingsMiniWindow {
                title: "Notificación"
                zoom: root.miniScale
                NotificationCard {
                    notif: sampleNotif
                    framed: true
                    paused: true
                }
            }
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

    // ---------- Fila de abajo ----------
    Row {
        spacing: Theme.spacing.md

        SettingsMiniWindow {
            title: "Lanzador"
            zoom: root.miniScale
            // Tamano que ocupa la cuadricula en el lanzador real (u = 1)
            LauncherGrid {
                u: 1
                width: 812
                height: 850
            }
        }
    }
}
