import QtQuick
import qs.theme

// Botón del pie del panel de ajustes
Rectangle {
    id: root

    property string label: ""
    property bool primary: false
    signal clicked()

    width: text.implicitWidth + 36
    height: 36
    radius: Theme.radius.md
    opacity: root.enabled ? 1 : 0.4
    color: root.primary ? Theme.primary : Theme.alpha(Theme.primary, mouse.containsMouse && root.enabled ? 0.18 : 0.06)
    border.width: 1
    border.color: Theme.alpha(Theme.primary, 0.4)

    Text {
        id: text
        anchors.centerIn: parent
        text: root.label
        color: root.primary ? Theme.primaryText : Theme.surfaceText
        font.family: Theme.font.ui
        font.pixelSize: Theme.font.sm
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}
