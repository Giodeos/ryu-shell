pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import qs.services

// ============================================================
//  Ryu Shell · Modo Gaming (4.21) · Super+Ctrl+G
//  Guarda cómo estaba todo y lo devuelve igual al salir.
//  Fondos: el filtro pasa a PIC y, si había un video, se pone
//  una imagen. Super+W solo pasa entre imágenes.
//  Guardián: avisa si CPU/GPU se calientan o si al mouse le
//  queda poca batería. No guarda registros.
//  Los ajustes del sistema (efectos, energía, suspensión,
//  indexador) van en sistema/gaming/ryu-gaming.sh.
// ============================================================

Singleton {
    id: root

    property bool active: false

    property bool previousDnd: false
    property bool previousRotating: false
    property string previousType: "all"
    property string previousWallpaper: ""

    // ---------- Guardián ----------
    readonly property int tempLimit: 85      // °C
    property bool cpuWarned: false
    property bool gpuWarned: false
    property bool mouseWarned: false

    function warn(title, body) {
        Quickshell.execDetached(["notify-send", "-u", "critical", "-a", "Ryu Guardián", title, body]);
    }

    function guard() {
        const cpu = Math.round(SystemStats.cpuTemp);
        const gpu = Math.round(SystemStats.gpuTemp);

        if (cpu >= root.tempLimit && !root.cpuWarned) {
            root.cpuWarned = true;
            root.warn("CPU caliente", cpu + " °C");
        } else if (cpu < root.tempLimit - 5) {
            root.cpuWarned = false;
        }

        if (gpu >= root.tempLimit && !root.gpuWarned) {
            root.gpuWarned = true;
            root.warn("GPU caliente", gpu + " °C");
        } else if (gpu < root.tempLimit - 5) {
            root.gpuWarned = false;
        }

        if (MouseBattery.low && !root.mouseWarned) {
            root.mouseWarned = true;
            root.warn("Mouse con poca batería", MouseBattery.level + " %");
        } else if (MouseBattery.charging) {
            root.mouseWarned = false;
        }
    }

    Timer {
        interval: 5000
        repeat: true
        running: root.active
        onTriggered: root.guard()
    }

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
        root.previousType = Wallpapers.typeFilter;
        root.previousWallpaper = Wallpapers.current;

        Notifications.dnd = true;
        Wallpapers.rotating = false;
        Wallpapers.restartBurn();

        // Sin guardar en disco: si la shell se reinicia, vuelve tu filtro
        Wallpapers.typeFilter = "pic";
        if (Wallpapers.isVideo(Wallpapers.current))
            Wallpapers.next();

        root.cpuWarned = false;
        root.gpuWarned = false;
        root.mouseWarned = false;
        SystemStats.users += 1;      // enciende la lectura de sensores

        root.active = true;
        root.system("on");
        Displays.offer();
    }

    function disable() {
        if (!root.active)
            return;

        SystemStats.users -= 1;

        Notifications.dnd = root.previousDnd;
        Wallpapers.typeFilter = root.previousType;
        Wallpapers.rotating = root.previousRotating;

        if (root.previousWallpaper !== "" && root.previousWallpaper !== Wallpapers.current)
            Wallpapers.apply(root.previousWallpaper);
        Wallpapers.restartBurn();

        root.active = false;
        Displays.close();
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
        function test(): void { root.warn("Prueba del guardián", "Así se verá un aviso"); }
    }
}