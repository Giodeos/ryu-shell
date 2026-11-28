import QtQuick
import Quickshell
import qs.theme

// ============================================================
//  Ryu Shell · Barra de una pantalla
//  Carga el diseño elegido en settings.json (bar.design):
//    "marco"    → D · Marco vivo (por defecto)
//    "glass"    → A · Glass continua
//    "islas"    → B · Islas
//    "compacta" → C · Compacta
//  Cualquier otro valor usa el Marco vivo.
//  Al cambiar el ajuste, la barra se reemplaza en vivo.
// ============================================================

Scope {
    id: root

    required property var modelData

    readonly property string design: Theme.barDesign
    readonly property bool floating: design === "glass" || design === "islas" || design === "compacta"

    // ---------- D · Marco vivo + sus cuatro franjas de reserva ----------
    // El borde con la barra reserva su alto; los otros, el grosor del marco.
    function edgeSize(edge) {
        return Theme.barPosition === edge ? Theme.size.barHeight : Theme.size.frame;
    }

    LazyLoader {
        active: !root.floating

        Scope {
            MarcoVivo {
                modelData: root.modelData
            }
            Exclusion {
                screen: root.modelData
                edge: "top"
                size: root.edgeSize("top")
            }
            Exclusion {
                screen: root.modelData
                edge: "bottom"
                size: root.edgeSize("bottom")
            }
            Exclusion {
                screen: root.modelData
                edge: "left"
                size: root.edgeSize("left")
            }
            Exclusion {
                screen: root.modelData
                edge: "right"
                size: root.edgeSize("right")
            }
        }
    }

    // ---------- A, B y C: barras flotantes ----------
    LazyLoader {
        active: root.design === "glass"
        BarGlass {
            modelData: root.modelData
        }
    }

    LazyLoader {
        active: root.design === "islas"
        BarIslas {
            modelData: root.modelData
        }
    }

    LazyLoader {
        active: root.design === "compacta"
        BarCompacta {
            modelData: root.modelData
        }
    }

    // Reserva de espacio de las flotantes: separación + alto de la barra
    LazyLoader {
        active: root.floating
        Exclusion {
            screen: root.modelData
            edge: Theme.barPosition
            size: Theme.size.barGap + Theme.size.barHeight
        }
    }
}
