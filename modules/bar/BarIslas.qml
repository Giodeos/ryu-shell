import QtQuick
import Quickshell
import qs.theme
import qs.widgets

// ============================================================
//  Ryu Shell · Diseño B · Islas
//  Tres cápsulas separadas que dejan ver el wallpaper entre
//  ellas. Cada isla crece con su contenido. Entre islas el
//  mouse pasa a las ventanas de abajo.
// ============================================================

BarWindow {
    id: bar

    fullLength: true

    mask: Region {
        Region { item: startIsland }
        Region { item: centerIsland }
        Region { item: endIsland }
    }

    // ---------- Isla de inicio: escritorios ----------
    Island {
        id: startIsland
        vertical: bar.vertical

        anchors.left: parent.left
        anchors.top: parent.top

        BarSection {
            vertical: bar.vertical

            Workspaces {
                screenName: bar.modelData.name
                vertical: bar.vertical
            }
        }
    }

    // ---------- Isla central: reloj ----------
    Island {
        id: centerIsland
        vertical: bar.vertical
        anchors.centerIn: parent

        Clock {
            vertical: bar.vertical
        }
    }

    // ---------- Isla final (sistema y bandeja, más adelante) ----------
    Island {
        id: endIsland
        vertical: bar.vertical

        anchors.right: parent.right
        anchors.bottom: parent.bottom

        BarSection {
            vertical: bar.vertical
        }
    }
}
