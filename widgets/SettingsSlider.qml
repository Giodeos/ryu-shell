import QtQuick
import qs.theme
import qs.widgets

// Porcentaje con la barra de nivel de la shell
Item {
    id: root

    property string title: ""
    property int percent: 0
    property string valueText: ""     // si se indica, reemplaza el "N %"
    signal picked(int value)

    width: parent ? parent.width : 500
    implicitHeight: 34

    RyuText {
        anchors.verticalCenter: parent.verticalCenter
        text: root.title
        color: Theme.surfaceText
        font.pixelSize: Theme.font.md
    }

    RyuLevelBar {
        id: bar
        x: 170
        width: root.width - x - 60
        anchors.verticalCenter: parent.verticalCenter
        value: root.percent / 100
        wheelEnabled: true
        onDragged: v => root.picked(Math.round(v * 100))
        onCommitted: v => root.picked(Math.round(v * 100))
    }

    RyuText {
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        text: root.valueText !== "" ? root.valueText : Math.round(bar.shownValue * 100) + " %"
        color: Theme.surfaceVariantText
        font.pixelSize: Theme.font.sm
    }
}
