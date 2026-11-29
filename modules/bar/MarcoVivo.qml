import QtQuick
import QtQuick.Shapes
import Quickshell
import Quickshell.Wayland
import qs.theme
import qs.widgets

// ============================================================
//  Ryu Shell · Diseño D · Marco vivo (por defecto)
//  Una capa del tamaño de la pantalla que dibuja el marco:
//  la barra en el borde elegido (arriba, abajo, izquierda o
//  derecha) y bordes finos en los otros tres, con esquinas
//  internas curvas y trazo de color. Solo la barra recibe
//  clics; el resto deja pasar el mouse a las ventanas.
//  Todo se mide en píxeles lógicos: se adapta a cada pantalla.
// ============================================================

PanelWindow {
    id: root

    required property var modelData
    screen: modelData

    // ---------- Medidas (salen del tema) ----------
    readonly property string pos: Theme.barPosition
    readonly property bool vertical: Theme.barVertical
    readonly property int barSize: Theme.size.barHeight
    readonly property int thin: Theme.size.frame
    readonly property int innerRadius: Theme.radius.xl

    readonly property int edgeTop: pos === "top" ? barSize : thin
    readonly property int edgeBottom: pos === "bottom" ? barSize : thin
    readonly property int edgeLeft: pos === "left" ? barSize : thin
    readonly property int edgeRight: pos === "right" ? barSize : thin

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
                x: root.edgeLeft
                y: root.edgeTop
                width: frame.width - root.edgeLeft - root.edgeRight
                height: frame.height - root.edgeTop - root.edgeBottom
                radius: root.innerRadius
            }
        }

        // Trazo fino de color en el borde interno
        ShapePath {
            fillColor: "transparent"
            strokeColor: Theme.barBorder
            strokeWidth: Theme.borderWidth

            PathRectangle {
                x: root.edgeLeft + 0.5
                y: root.edgeTop + 0.5
                width: frame.width - root.edgeLeft - root.edgeRight - 1
                height: frame.height - root.edgeTop - root.edgeBottom - 1
                radius: root.innerRadius
            }
        }
    }

    // ---------- Barra (única zona que recibe clics) ----------
    Item {
        id: barArea
        x: root.pos === "right" ? frame.width - root.barSize : 0
        y: root.pos === "bottom" ? frame.height - root.barSize : 0
        width: root.vertical ? root.barSize : frame.width
        height: root.vertical ? frame.height : root.barSize

        // Inicio (izquierda o arriba): escritorios
        Grid {
            id: startSection
            rows: root.vertical ? -1 : 1
            columns: root.vertical ? 1 : -1
            spacing: Theme.spacing.sm

            anchors.left: root.vertical ? undefined : parent.left
            anchors.leftMargin: Theme.spacing.lg
            anchors.verticalCenter: root.vertical ? undefined : parent.verticalCenter
            anchors.top: root.vertical ? parent.top : undefined
            anchors.topMargin: Theme.spacing.lg
            anchors.horizontalCenter: root.vertical ? parent.horizontalCenter : undefined

            Workspaces {
                screenName: root.modelData.name
                vertical: root.vertical
            }
        }

        // Centro: reloj
        Clock {
            anchors.centerIn: parent
            vertical: root.vertical
        }

        // Final (derecha o abajo): sistema y bandeja, más adelante
        Grid {
            id: endSection
            rows: root.vertical ? -1 : 1
            columns: root.vertical ? 1 : -1
            spacing: Theme.spacing.sm

            anchors.right: root.vertical ? undefined : parent.right
            anchors.rightMargin: Theme.spacing.lg
            anchors.verticalCenter: root.vertical ? undefined : parent.verticalCenter
            anchors.bottom: root.vertical ? parent.bottom : undefined
            anchors.bottomMargin: Theme.spacing.lg
            anchors.horizontalCenter: root.vertical ? parent.horizontalCenter : undefined
        }
    }
}