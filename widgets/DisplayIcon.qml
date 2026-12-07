import QtQuick
import qs.theme
import qs.services

Item {
    id: ic

    property real unit: 1
    property bool backOn: false
    property bool frontOn: false
    property bool cancel: false

    readonly property color dotC: Qt.rgba(0.35, 0.15, 0.15, 0.8)

    scale: cancel ? 1 : unit * 1.55

    // ✕ de Cancelar
    Rectangle {
        visible: ic.cancel
        anchors.centerIn: parent
        width: 88 * ic.unit
        height: 11 * ic.unit
        radius: height / 2
        rotation: 45
        color: Theme.surfaceText
    }
    Rectangle {
        visible: ic.cancel
        anchors.centerIn: parent
        width: 88 * ic.unit
        height: 11 * ic.unit
        radius: height / 2
        rotation: -45
        color: Theme.surfaceText
    }

    // Dos monitores: 0 = el de atrás (otro), 1 = el de adelante (principal)
    Item {
        visible: !ic.cancel
        x: -46
        y: -30.5

        Repeater {
            model: 2

            delegate: Item {
                id: mon
                required property int index
                readonly property bool on: index === 0 ? ic.backOn : ic.frontOn
                readonly property color c: on ? Theme.primary : Qt.darker(Theme.primary, 1.8)

                x: index === 0 ? 30 : 4
                y: index === 0 ? 0 : 17

                Rectangle { width: 58; height: 35; radius: 4; color: mon.c }
                Rectangle { x: 17.4; y: 38; width: 23.2; height: 5; radius: 2; color: mon.c }

                Item {
                    visible: mon.on
                    Rectangle { x: 4; y: 4; width: 50; height: 8; color: Qt.rgba(1, 1, 1, 0.85) }
                    Rectangle { x: 43; y: 7; width: 2; height: 2; radius: 1; color: ic.dotC }
                    Rectangle { x: 46.5; y: 7; width: 2; height: 2; radius: 1; color: ic.dotC }
                    Rectangle { x: 50; y: 7; width: 2; height: 2; radius: 1; color: ic.dotC }
                    Rectangle { x: 4; y: 15; width: 14; height: 16; color: Qt.rgba(1, 1, 1, 0.55) }
                    Rectangle { x: 19.5; y: 15; width: 34; height: 16; color: Qt.rgba(1, 1, 1, 0.9) }
                }
            }
        }
    }
}