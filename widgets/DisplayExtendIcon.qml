import QtQuick
import qs.theme
import qs.services

Item {
    id: ex

    property real unit: 1
    property bool toLeft: false

    readonly property real cutX: toLeft ? 30 : 57
    readonly property color lightC: Qt.lighter(Theme.primary, 1.15)
    readonly property color darkC: Qt.darker(Theme.primary, 1.30)
    readonly property color edgeC: Qt.rgba(1, 1, 1, 0.9)
    readonly property color dotC: Qt.rgba(0.35, 0.15, 0.15, 0.8)
    readonly property real lightX: toLeft ? -1 : 30
    readonly property real darkX: toLeft ? 30 : -1
    readonly property real leftWinX: toLeft ? 6 : 33
    readonly property real leftBodyX: toLeft ? 15.5 : 42.5
    readonly property real leftGap: toLeft ? 2 : 5
    readonly property real rightWinX: cutX + 3.5

    scale: unit * 1.512

    Item {
        x: -43.5
        y: -22

        // monitor claro (el otro)
        Rectangle {
            x: ex.lightX; y: 0; width: 58; height: 35; radius: 4
            color: ex.lightC
            border.color: ex.edgeC
            border.width: 1.5
        }
        Rectangle {
            x: ex.lightX + 17.4; y: 38; width: 23.2; height: 5; radius: 2
            color: ex.lightC
            border.color: ex.edgeC
            border.width: 1.5
        }

        // monitor oscuro (el principal)
        Rectangle {
            x: ex.darkX; y: 0; width: 58; height: 35; radius: 4
            color: ex.darkC
            border.color: ex.edgeC
            border.width: 1.5
        }
        Rectangle {
            x: ex.darkX + 17.4; y: 38; width: 23.2; height: 5; radius: 2
            color: ex.darkC
            border.color: ex.edgeC
            border.width: 1.5
        }

        // ventana de la pantalla izquierda
        Rectangle { x: ex.leftWinX; y: 5.5; width: ex.cutX - ex.leftWinX - ex.leftGap; height: 7; color: Qt.rgba(1, 1, 1, 0.92) }
        Rectangle { x: ex.leftWinX; y: 14.5; width: 8; height: 15; color: Qt.rgba(1, 1, 1, 0.6) }
        Rectangle { x: ex.leftBodyX; y: 14.5; width: ex.cutX - ex.leftBodyX - ex.leftGap; height: 15; color: Qt.rgba(1, 1, 1, 0.95) }

        // ventana de la pantalla derecha
        Rectangle { x: ex.rightWinX; y: 5.5; width: 20; height: 7; color: Qt.rgba(1, 1, 1, 0.92) }
        Rectangle { x: ex.rightWinX; y: 14.5; width: 20; height: 15; color: Qt.rgba(1, 1, 1, 0.95) }
        Rectangle { x: ex.rightWinX + 9; y: 8; width: 2; height: 2; radius: 1; color: ex.dotC }
        Rectangle { x: ex.rightWinX + 12.5; y: 8; width: 2; height: 2; radius: 1; color: ex.dotC }
        Rectangle { x: ex.rightWinX + 16; y: 8; width: 2; height: 2; radius: 1; color: ex.dotC }
    }
}