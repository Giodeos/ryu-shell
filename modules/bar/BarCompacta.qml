import QtQuick
import qs.theme
import qs.widgets

// ============================================================
//  Ryu Shell · Diseño C · Compacta
//  Como la barra contraída de ML4W: una sola cápsula centrada
//  en el borde que solo ocupa lo que necesita.
//  Horizontal: reloj apilado (hora arriba, fecha abajo).
//  Vertical: reloj vertical.
// ============================================================

BarWindow {
    id: bar

    fullLength: false
    lengthHint: bar.vertical ? capsule.implicitHeight : capsule.implicitWidth

    Island {
        id: capsule
        anchors.fill: parent
        vertical: bar.vertical
        round: false

        Grid {
            rows: bar.vertical ? -1 : 1
            columns: bar.vertical ? 1 : -1
            spacing: Theme.spacing.lg
            horizontalItemAlignment: Grid.AlignHCenter
            verticalItemAlignment: Grid.AlignVCenter

            // Inicio: escritorios (el lanzador, más adelante)
            BarSection {
                vertical: bar.vertical

                Workspaces {
                    screenName: bar.modelData.name
                    vertical: bar.vertical
                }
            }

            // Reloj
            Clock {
                vertical: bar.vertical
                stacked: !bar.vertical
            }

            // Final (sistema y bandeja, más adelante)
            BarSection {
                vertical: bar.vertical
            }
        }
    }
}
