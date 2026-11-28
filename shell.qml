//@ pragma UseQApplication
import QtQuick
import Quickshell
import qs.theme
import qs.modules.bar

// ============================================================
//  Ryu Shell · Archivo principal
//  Diseño D · Marco vivo en cada pantalla (KTC y TV),
//  con sus cuatro franjas de reserva de espacio.
// ============================================================

ShellRoot {
    Variants {
        model: Quickshell.screens

        Scope {
            id: perScreen
            required property var modelData

            MarcoVivo {
                modelData: perScreen.modelData
            }

            Exclusion {
                screen: perScreen.modelData
                edge: "top"
                size: Theme.size.barHeight
            }
            Exclusion {
                screen: perScreen.modelData
                edge: "left"
                size: 6
            }
            Exclusion {
                screen: perScreen.modelData
                edge: "right"
                size: 6
            }
            Exclusion {
                screen: perScreen.modelData
                edge: "bottom"
                size: 6
            }
        }
    }
}