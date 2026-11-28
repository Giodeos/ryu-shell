import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.theme
import qs.widgets

// ============================================================
//  Ryu Shell · Barra (una por pantalla)
//  Esqueleto: izquierda | centro (reloj) | derecha
// ============================================================

PanelWindow {
    id: bar

    required property var modelData
    screen: modelData

    anchors {
        top: true
        left: true
        right: true
    }
    margins {
        top: Theme.spacing.sm
        left: Theme.spacing.sm
        right: Theme.spacing.sm
    }

    implicitHeight: Theme.size.barHeight
    color: "transparent"

    WlrLayershell.namespace: "dock"
    WlrLayershell.layer: WlrLayer.Top

    Rectangle {
        id: body
        anchors.fill: parent
        radius: Theme.radius.lg
        color: Theme.barBackground
        border.width: Theme.borderWidth
        border.color: Theme.barBorder

        // ---------- Izquierda (workspaces, tarea 4.3) ----------
        Row {
            id: leftSection
            anchors.left: parent.left
            anchors.leftMargin: Theme.spacing.md
            anchors.verticalCenter: parent.verticalCenter
            spacing: Theme.spacing.sm
        }

        // ---------- Centro ----------
        Clock {
            id: clock
            anchors.centerIn: parent
        }

        // ---------- Derecha (sistema, bandeja, más adelante) ----------
        Row {
            id: rightSection
            anchors.right: parent.right
            anchors.rightMargin: Theme.spacing.md
            anchors.verticalCenter: parent.verticalCenter
            spacing: Theme.spacing.sm
        }
    }
}