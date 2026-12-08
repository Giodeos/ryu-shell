import QtQuick
import qs.theme
import qs.widgets

// Miniatura que se puede elegir (diseño o posición de la barra)
Column {
    id: root

    property string label: ""
    property string design: "ryuketsu"
    property string position: "top"
    property bool active: false
    signal picked()

    spacing: Theme.spacing.sm

    Rectangle {
        width: root.width
        height: Math.round((width - 8) * 9 / 16) + 8
        radius: Theme.radius.lg
        color: "transparent"
        border.width: root.active ? 3 : 1
        border.color: root.active || mouse.containsMouse ? Theme.primary : Theme.alpha(Theme.primary, 0.25)

        SettingsPreview {
            anchors.fill: parent
            anchors.margins: 4
            virtualWidth: 760
            design: root.design
            position: root.position
        }

        MouseArea {
            id: mouse
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: root.picked()
        }
    }

    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        text: root.label
        color: root.active ? Theme.primary : Theme.surfaceText
        font.family: Theme.font.ui
        font.pixelSize: Theme.font.md
    }
}
