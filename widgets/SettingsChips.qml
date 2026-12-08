import QtQuick
import qs.theme

// Fila de opciones: nombre a la izquierda, botones a la derecha
Item {
    id: root

    property string title: ""
    property var options: []        // [{ id, label }]
    property string current: ""
    signal picked(string id)

    width: parent ? parent.width : 500
    implicitHeight: Math.max(34, flow.implicitHeight)

    Text {
        y: 7
        text: root.title
        color: Theme.surfaceText
        font.family: Theme.font.ui
        font.pixelSize: Theme.font.md
    }

    Flow {
        id: flow
        x: 170
        width: root.width - x
        spacing: Theme.spacing.sm

        Repeater {
            model: root.options

            Rectangle {
                id: chip
                required property var modelData
                readonly property bool active: root.current === chip.modelData.id

                width: label.implicitWidth + 28
                height: 34
                radius: Theme.radius.md
                color: chip.active ? Theme.primary
                    : Theme.alpha(Theme.primary, mouse.containsMouse ? 0.16 : 0.06)
                border.width: 1
                border.color: Theme.alpha(Theme.primary, 0.4)

                Text {
                    id: label
                    anchors.centerIn: parent
                    text: chip.modelData.label
                    color: chip.active ? Theme.primaryText : Theme.surfaceText
                    font.family: Theme.font.ui
                    font.pixelSize: Theme.font.sm
                }

                MouseArea {
                    id: mouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.picked(chip.modelData.id)
                }
            }
        }
    }
}
