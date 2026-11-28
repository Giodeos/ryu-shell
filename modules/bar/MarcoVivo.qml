import QtQuick
import QtQuick.Shapes
import Quickshell
import Quickshell.Wayland
import qs.theme
import qs.widgets

// ============================================================
//  Ryu Shell · Diseño D · Marco vivo (por defecto)
//  Una capa del tamaño de la pantalla que dibuja el marco:
//  barra arriba, bordes finos a los lados y abajo, esquinas
//  internas curvas y trazo de color. Solo la barra recibe
//  clics; el resto deja pasar el mouse a las ventanas.
//  Todo se mide en píxeles lógicos: se adapta a cada pantalla.
// ============================================================

PanelWindow {
    id: root

    required property var modelData
    screen: modelData

    // Medidas del marco (salen del tema)
    readonly property int frameTop: Theme.size.barHeight
    readonly property int frameSide: 6
    readonly property int innerRadius: Theme.radius.xl

    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }

    exclusionMode: ExclusionMode.Ignore
    color: "transparent"
    mask: Region { item: barArea }

    WlrLayershell.namespace: "dock"
    WlrLayershell.layer: WlrLayer.Top

    // ---------- Marco ----------
    Shape {
        id: frame
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer

        // Relleno: toda la pantalla menos el hueco central redondeado
        ShapePath {
            fillColor: Theme.barBackground
            strokeColor: "transparent"
            fillRule: ShapePath.OddEvenFill

            PathRectangle {
                x: 0
                y: 0
                width: frame.width
                height: frame.height
            }
            PathRectangle {
                x: root.frameSide
                y: root.frameTop
                width: frame.width - root.frameSide * 2
                height: frame.height - root.frameTop - root.frameSide
                radius: root.innerRadius
            }
        }

        // Trazo fino de color en el borde interno
        ShapePath {
            fillColor: "transparent"
            strokeColor: Theme.barBorder
            strokeWidth: Theme.borderWidth

            PathRectangle {
                x: root.frameSide + 0.5
                y: root.frameTop + 0.5
                width: frame.width - root.frameSide * 2 - 1
                height: frame.height - root.frameTop - root.frameSide - 1
                radius: root.innerRadius
            }
        }
    }

    // ---------- Barra (única zona que recibe clics) ----------
    Item {
        id: barArea
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        height: root.frameTop

        // Izquierda: workspaces (tarea 4.3)
        Row {
            id: leftSection
            anchors.left: parent.left
            anchors.leftMargin: Theme.spacing.lg
            anchors.verticalCenter: parent.verticalCenter
            spacing: Theme.spacing.sm
        }

        // Centro: reloj
        Clock {
            anchors.centerIn: parent
        }

        // Derecha: sistema y bandeja (más adelante)
        Row {
            id: rightSection
            anchors.right: parent.right
            anchors.rightMargin: Theme.spacing.lg
            anchors.verticalCenter: parent.verticalCenter
            spacing: Theme.spacing.sm
        }
    }
}