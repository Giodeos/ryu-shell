import QtQuick
import qs.theme
import qs.widgets

// ============================================================
//  Ryu Shell · Barra delgada con llama (horizontal o vertical)
//  value: 0 a 1. La llama marca el nivel.
//  Clic o arrastre → dragged(v) mientras se mueve y
//  committed(v) al soltar. Rueda → committed(valor ± 5 %).
// ============================================================

Item {
    id: root

    property real value: 0
    property bool vertical: false
    property bool wheelEnabled: true
    property int flameSize: 18
    readonly property bool pressed: area.pressed
    signal dragged(real v)
    signal committed(real v)

    implicitWidth: root.vertical ? 28 : 200
    implicitHeight: root.vertical ? 120 : 24

    // Mientras se arrastra manda el mouse
    property real dragValue: 0
    readonly property real shownValue: Math.max(0, Math.min(1, area.pressed ? root.dragValue : root.value))

    readonly property int line: 3
    readonly property int pad: Math.round(root.flameSize / 2)
    readonly property real span: (root.vertical ? root.height - root.flameSize : root.width - root.pad * 2)

    // Fondo
    Rectangle {
        x: root.vertical ? Math.round((root.width - root.line) / 2) : root.pad
        y: root.vertical ? root.flameSize : root.height - root.line - 4
        width: root.vertical ? root.line : root.span
        height: root.vertical ? root.span : root.line
        radius: root.line / 2
        color: Theme.alpha(Theme.primary, 0.22)
    }

    // Lleno
    Rectangle {
        x: root.vertical ? Math.round((root.width - root.line) / 2) : root.pad
        y: root.vertical ? root.height - height : root.height - root.line - 4
        width: root.vertical ? root.line : root.span * root.shownValue
        height: root.vertical ? root.span * root.shownValue : root.line
        radius: root.line / 2
        color: Theme.primary
    }

    RyuFlame {
        size: root.flameSize
        color: Theme.primary
        x: root.vertical ? Math.round((root.width - width) / 2)
                         : Math.round(root.pad + root.span * root.shownValue - width / 2)
        y: root.vertical ? Math.round(root.height - root.span * root.shownValue - height + 3)
                         : root.height - height - 4
    }

    MouseArea {
        id: area
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        preventStealing: true

        function valueAt(mouse) {
            const v = root.vertical ? (root.height - mouse.y) / root.span
                                    : (mouse.x - root.pad) / root.span;
            return Math.max(0, Math.min(1, v));
        }

        onPressed: mouse => { root.dragValue = valueAt(mouse); root.dragged(root.dragValue); }
        onPositionChanged: mouse => {
            if (!pressed) return;
            root.dragValue = valueAt(mouse);
            root.dragged(root.dragValue);
        }
        onReleased: root.committed(root.dragValue)
        onWheel: wheel => {
            if (!root.wheelEnabled) return;
            const step = wheel.angleDelta.y > 0 ? 0.05 : -0.05;
            root.committed(Math.max(0, Math.min(1, root.value + step)));
        }
    }
}
