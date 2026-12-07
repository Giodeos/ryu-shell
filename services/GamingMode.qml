pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import qs.services

// ============================================================
//  Ryu Shell · Modo Gaming (4.21) · Super+Ctrl+G
//  Guarda cómo estaba todo y lo devuelve igual al salir.
//  Los ajustes del sistema (efectos, energía, suspensión,
//  indexador) van en sistema/gaming/ryu-gaming.sh.
// ============================================================

Singleton {
    id: root

    property bool active: false

    property bool previousDnd: false
    property bool previousRotating: false

    function system(action) {
        Quickshell.execDetached(["bash", Quickshell.shellPath("sistema/gaming/ryu-gaming.sh"), action]);
    }

    // Si la shell se reinició con el modo puesto, restaura el sistema
    Component.onCompleted: root.system("off")

    function enable() {
        if (root.active)
            return;

        root.previousDnd = Notifications.dnd;
        root.previousRotating = Wallpapers.rotating;

        Notifications.dnd = true;
        Wallpapers.rotating = false;
        Wallpapers.restartBurn();

        root.active = true;
        root.system("on");
    }

    function disable() {
        if (!root.active)
            return;

        Notifications.dnd = root.previousDnd;
        Wallpapers.rotating = root.previousRotating;
        Wallpapers.restartBurn();

        root.active = false;
        root.system("off");
    }

    function toggle() {
        if (root.active)
            root.disable();
        else
            root.enable();
    }

    IpcHandler {
        target: "gaming"
        function toggle(): void { root.toggle(); }
        function on(): void { root.enable(); }
        function off(): void { root.disable(); }
    }
}