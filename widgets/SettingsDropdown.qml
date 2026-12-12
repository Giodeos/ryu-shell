import QtQuick
import qs.theme

// Lista desplegable: nombre a la izquierda y caja con la opcion elegida.
// Al pulsar se abre la lista debajo (sin ventana aparte); elegir cierra la lista.
// options: [{ id, label, font }]  (font es opcional: muestra el nombre con esa tipografia)
Item {
    id: root

    property string title: ""
    property var options: []
    property string current: ""
    property bool open: false
    property int boxWidth: 260
    signal picked(string id)

    readonly property var currentOption: root.options.find(o => o.id === root.current) ?? null

    width: parent ? parent.width : 500
    implicitHeight: box.height + (root.open ? list.height + Theme.spacing.xs : 0)

    RyuText {
        y: 7
        text: root.title
        color: Theme.surfaceText
        size: Theme.font.md
    }

    Rectangle {
        id: box
        x: 170
        width: root.boxWidth
        height: 34
        radius: Theme.radius.md
        color: Theme.alpha(Theme.primary, (boxMouse.containsMouse || root.open) ? 0.16 : 0.06)
        border.width: 1
        border.color: Theme.alpha(Theme.primary, 0.4)

        RyuText {
            x: 14
            anchors.verticalCenter: parent.verticalCenter
            text: root.currentOption ? root.currentOption.label : ""
            color: Theme.surfaceText
            size: Theme.font.sm
            font.family: (root.currentOption && root.currentOption.font) ? root.currentOption.font : Theme.font.ui
        }

        RyuText {
            anchors.right: parent.right
            anchors.rightMargin: 14
            anchors.verticalCenter: parent.verticalCenter
            text: root.open ? "▴" : "▾"
            color: Theme.primary
            size: Theme.font.sm
        }

        MouseArea {
            id: boxMouse
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: root.open = !root.open
        }
    }

    Rectangle {
        id: list
        visible: root.open
        x: 170
        y: box.height + Theme.spacing.xs
        width: root.boxWidth
        height: col.height + 8
        radius: Theme.radius.md
        color: Theme.surfaceContainerHigh
        border.width: 1
        border.color: Theme.alpha(Theme.primary, 0.4)

        Column {
            id: col
            x: 4
            y: 4
            width: parent.width - 8

            Repeater {
                model: root.options

                Rectangle {
                    id: row
                    required property var modelData
                    readonly property bool active: root.current === row.modelData.id

                    width: col.width
                    height: 32
                    radius: Theme.radius.md
                    color: row.active ? Theme.alpha(Theme.primary, 0.22)
                        : Theme.alpha(Theme.primary, rowMouse.containsMouse ? 0.1 : 0)

                    RyuText {
                        x: 10
                        anchors.verticalCenter: parent.verticalCenter
                        text: row.modelData.label
                        color: row.active ? Theme.primary : Theme.surfaceText
                        size: Theme.font.sm
                        font.family: row.modelData.font ?? Theme.font.ui
                    }

                    MouseArea {
                        id: rowMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            root.open = false;
                            root.picked(row.modelData.id);
                        }
                    }
                }
            }
        }
    }
}
