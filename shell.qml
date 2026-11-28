//@ pragma UseQApplication
import QtQuick
import Quickshell
import qs.theme
import qs.modules.bar

// ============================================================
//  Ryu Shell · Archivo principal
//  Diseño D · Marco vivo en cada pantalla (KTC y TV),
//  con sus cuatro franjas de reserva de espacio.
//  El borde con la barra reserva su alto; los otros, el
//  grosor del marco. Todo sale de settings.json.
// ============================================================

ShellRoot {
    Variants {
        model: Quickshell.screens

        Scope {
            id: perScreen
            required property var modelData

            function edgeSize(edge) {
                return Theme.barPosition === edge ? Theme.size.barHeight : Theme.size.frame;
            }

            MarcoVivo {
                modelData: perScreen.modelData
            }

            Exclusion {
                screen: perScreen.modelData
                edge: "top"
                size: perScreen.edgeSize("top")
            }
            Exclusion {
                screen: perScreen.modelData
                edge: "bottom"
                size: perScreen.edgeSize("bottom")
            }
            Exclusion {
                screen: perScreen.modelData
                edge: "left"
                size: perScreen.edgeSize("left")
            }
            Exclusion {
                screen: perScreen.modelData
                edge: "right"
                size: perScreen.edgeSize("right")
            }
        }
    }
}