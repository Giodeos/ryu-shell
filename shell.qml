//@ pragma UseQApplication
import QtQuick
import QtQuick.Layouts
import Quickshell
import qs.theme

// ============================================================
//  Ryu Shell · Archivo principal
//  Por ahora muestra una ventana de prueba del tema.
//  En la tarea 4.2 aquí se cargará la barra.
// ============================================================

ShellRoot {
    FloatingWindow {
        id: preview
        title: "Ryu Shell · Prueba de tema"
        implicitWidth: 560
        implicitHeight: 420
        color: Theme.background

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: Theme.spacing.xl
            spacing: Theme.spacing.lg

            Text {
                text: "Ryu Shell"
                font.family: Theme.font.ui
                font.pixelSize: Theme.font.xl
                font.weight: Theme.font.bold
                color: Theme.primary
            }

            Text {
                text: "Space Grotesk · texto de interfaz " + Theme.font.md + " px"
                font.family: Theme.font.ui
                font.pixelSize: Theme.font.md
                color: Theme.surfaceText
            }

            RowLayout {
                spacing: Theme.spacing.xs
                Text {
                    text: "09"
                    font.family: Theme.font.clock
                    font.pixelSize: Theme.font.lg
                    font.weight: Theme.font.medium
                    font.features: { "tnum": 1 }
                    color: Theme.clockText
                }
                Text {
                    text: ":"
                    font.family: Theme.font.clock
                    font.pixelSize: Theme.font.lg
                    color: Theme.primary
                }
                Text {
                    text: "47"
                    font.family: Theme.font.clock
                    font.pixelSize: Theme.font.lg
                    font.weight: Theme.font.medium
                    font.features: { "tnum": 1 }
                    color: Theme.clockText
                }
                Text {
                    text: "a.m."
                    font.family: Theme.font.clock
                    font.pixelSize: Math.round(Theme.font.lg * 0.42)
                    color: Theme.primary
                    Layout.alignment: Qt.AlignBottom
                    Layout.bottomMargin: 3
                }
            }

            Text {
                text: "\uf0e7  \uf1eb  \uf028  \uf240"
                font.family: Theme.font.icons
                font.pixelSize: Theme.size.systemIcon
                color: Theme.secondary
            }

            Text {
                text: "PAC-MAN"
                font.family: Theme.font.titlePacman
                font.pixelSize: Theme.font.sm
                color: Theme.pacman.yellow
            }

            Text {
                text: "Dragón"
                font.family: Theme.font.titleDragon
                font.pixelSize: Theme.font.lg
                color: Theme.tertiary
            }

            // Muestra de barra con fondo teñido
            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: Theme.size.barHeight
                radius: Theme.radius.lg
                color: Theme.barBackground
                border.width: Theme.borderWidth
                border.color: Theme.barBorder

                Text {
                    anchors.centerIn: parent
                    text: "Barra · estilo " + Theme.surfaceStyle + " · tinte " + Math.round(Theme.barTint * 100) + " %"
                    font.family: Theme.font.ui
                    font.pixelSize: Theme.font.sm
                    color: Theme.surfaceText
                }
            }

            Item { Layout.fillHeight: true }
        }
    }
}