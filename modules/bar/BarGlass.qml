import QtQuick
import qs.theme
import qs.widgets

// ============================================================
//  Ryu Shell · Diseño A · Glass continua
//  Como RyuBar: una sola barra flotante de borde a borde.
//  Inicio (workspaces) | centro (reloj) | final (sistema).
//  Horizontal arriba/abajo o vertical izquierda/derecha.
// ============================================================

BarWindow {
    id: bar

    fullLength: true

    Rectangle {
        id: body
        anchors.fill: parent
        radius: Theme.radius.lg
        color: Theme.barBackground
        border.width: Theme.borderWidth
        border.color: Theme.barBorder

        // ---------- Inicio: escritorios ----------
        BarSection {
            id: startSection
            vertical: bar.vertical

            anchors.left: bar.vertical ? undefined : parent.left
            anchors.leftMargin: Theme.spacing.lg
            anchors.verticalCenter: bar.vertical ? undefined : parent.verticalCenter
            anchors.top: bar.vertical ? parent.top : undefined
            anchors.topMargin: Theme.spacing.lg
            anchors.horizontalCenter: bar.vertical ? parent.horizontalCenter : undefined

            Workspaces {
                screenName: bar.modelData.name
                vertical: bar.vertical
            }
        }

        // ---------- Centro: reloj ----------
        Clock {
            anchors.centerIn: parent
            vertical: bar.vertical
        }

        // ---------- Final (sistema y bandeja, más adelante) ----------
        BarSection {
            id: endSection
            vertical: bar.vertical

            anchors.right: bar.vertical ? undefined : parent.right
            anchors.rightMargin: Theme.spacing.lg
            anchors.verticalCenter: bar.vertical ? undefined : parent.verticalCenter
            anchors.bottom: bar.vertical ? parent.bottom : undefined
            anchors.bottomMargin: Theme.spacing.lg
            anchors.horizontalCenter: bar.vertical ? parent.horizontalCenter : undefined
        }
    }
}
