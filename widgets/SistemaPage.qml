import QtQuick
import QtQuick.Shapes
import Quickshell
import Quickshell.Io
import qs.theme
import qs.services

// ============================================================
//  Ryu Shell · Pestaña "Sistema" del menú
//  Anillos: CPU, GPU, RAM (temperatura grande, uso abajo) y
//  NVMe (temperatura grande, marca del disco abajo).
//  Mouse (4.6): batería del ATTACK SHARK X3 (solo si hay
//  receptor). Usa la llama de los escritorios (RyuFlame):
//    en batería → barra delgada que termina en el centro de
//                 una llama que flamea (mecha); al 100 % la
//                 llama queda en la punta. ≤ 20 %: color de
//                 error y la llama se aviva y se apaga.
//                 Dormido: llama en silueta, atenuada.
//    cargando   → 10 llamas: de la 1 a la 9 se encienden y se
//                 quedan; la 10.ª (más grande) parpadea ~3 s y
//                 vuelve a empezar.
//  Más consumo: los 3 programas que más CPU usan ahora
//  (se suman los procesos de un mismo programa; se ignoran
//  los hilos del kernel, que no usan RAM).
//  Brillo (4.9): barra del brillo del monitor (KTC, por KDE);
//  arrastre, clic o rueda. Solo si KDE controla el monitor.
//  "Monitor del sistema →" abre el monitor de KDE.
//  Solo mide mientras esta página existe (pestaña abierta).
// ============================================================

Column {
    id: root

    spacing: Theme.spacing.md

    // ---------- Activar las lecturas solo mientras se ve ----------
    // (y mientras se ve, no sale el aviso en pantalla)
    Component.onCompleted: { SystemStats.users++; Osd.menuUsers++; }
    Component.onDestruction: { SystemStats.users--; Osd.menuUsers--; }

    // ---------- Marca del disco (primera palabra del modelo) ----------
    FileView {
        id: diskModel
        path: SystemStats.nvmeHwmon ? SystemStats.nvmeHwmon + "/device/model" : ""
        blockLoading: true
        printErrors: false
    }

    readonly property string diskBrand: {
        const t = diskModel.path !== "" ? diskModel.text().trim() : "";
        return t !== "" ? t.split(/\s+/)[0] : "disco";
    }

    // ---------- Programas que más consumen ----------
    property var topApps: []

    Timer {
        interval: 2500
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: if (!topProc.running) topProc.running = true
    }

    Process {
        id: topProc
        command: ["sh", "-c",
            "LC_ALL=C top -b -n 2 -d 0.5 -e k -w 512 -o %CPU | awk '/^ *PID/{n++; next} n==2 && $1 ~ /^[0-9]+$/' | head -n 80; echo CORES:$(nproc)"]
        stdout: StdioCollector {
            onStreamFinished: {
                const lines = this.text.trim().split("\n");
                let cores = 1;
                const apps = {};
                for (let i = 0; i < lines.length; i++) {
                    const line = lines[i].trim();
                    if (line.startsWith("CORES:")) { cores = Number(line.slice(6)) || 1; continue; }
                    const f = line.split(/\s+/);
                    if (f.length < 12) continue;
                    const name = f.slice(11).join(" ");
                    if (name === "top" || name === "awk" || name === "sh" || name === "head") continue;
                    const resKiB = parseFloat(f[5]) || 0;
                    if (resKiB <= 0) continue;                 // hilos del kernel
                    const cpu = parseFloat(f[8]) || 0;
                    if (!apps[name]) apps[name] = { name: name, cpu: 0, ram: 0 };
                    apps[name].cpu += cpu;
                    apps[name].ram += resKiB;
                }
                const list = Object.keys(apps).map(k => apps[k]);
                list.sort((a, b) => (b.cpu - a.cpu) || (b.ram - a.ram));
                root.topApps = list.slice(0, 3).map(a => ({
                    name: a.name.charAt(0).toUpperCase() + a.name.slice(1),
                    cpu: (a.cpu / cores).toFixed(1).replace(".", ",") + "%",
                    ram: root.formatRam(a.ram)
                }));
            }
        }
    }

    function formatRam(kib) {
        if (kib >= 1048576) return (kib / 1048576).toFixed(1).replace(".", ",") + " GiB";
        return Math.round(kib / 1024) + " MiB";
    }

    function pct(v) { return Math.round(v * 100) + "%"; }
    function deg(v) { return v > 0 ? Math.round(v) + " °C" : "– °C"; }

    // ---------- Anillo ----------
    component Ring: Column {
        id: ring

        property real value: 0          // 0..1
        property int glyph: 0
        property string label: ""
        property string main: ""        // grande (temperatura)
        property string sub: ""         // pequeño (uso o marca)
        property color tint: Theme.primary

        width: (root.width - Theme.spacing.sm * 3) / 4
        spacing: 4

        Item {
            width: 52
            height: 52
            anchors.horizontalCenter: parent.horizontalCenter

            Shape {
                anchors.fill: parent
                preferredRendererType: Shape.CurveRenderer

                // Fondo del anillo
                ShapePath {
                    fillColor: Theme.alpha(ring.tint, 0.08)
                    strokeColor: Theme.alpha(ring.tint, 0.2)
                    strokeWidth: 4
                    PathAngleArc { centerX: 26; centerY: 26; radiusX: 22; radiusY: 22; startAngle: 0; sweepAngle: 360 }
                }

                // Avance
                ShapePath {
                    fillColor: "transparent"
                    strokeColor: ring.tint
                    strokeWidth: 4
                    capStyle: ShapePath.RoundCap
                    PathAngleArc {
                        centerX: 26; centerY: 26; radiusX: 22; radiusY: 22
                        startAngle: -90
                        sweepAngle: Math.max(0.5, Math.min(1, ring.value) * 360)
                    }
                }
            }

            Text {
                anchors.centerIn: parent
                text: String.fromCodePoint(ring.glyph)
                font.family: Theme.font.icons
                font.pixelSize: 22
                color: ring.tint
            }
        }

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: ring.label
            font.family: Theme.font.ui
            font.pixelSize: Theme.font.xs
            font.letterSpacing: 0.6
            color: Theme.surfaceVariantText
        }

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: ring.main
            font.family: Theme.font.clock
            font.pixelSize: Theme.font.md
            font.weight: Theme.font.bold
            color: Theme.clockText
        }

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: ring.sub
            font.family: Theme.font.ui
            font.pixelSize: Theme.font.xs
            color: Theme.surfaceVariantText
        }
    }

    // ---------- Fila de anillos ----------
    Row {
        width: parent.width
        spacing: Theme.spacing.sm

        Ring {
            glyph: 0xF061A
            label: "CPU"
            value: SystemStats.cpuUsage
            main: root.deg(SystemStats.cpuTemp)
            sub: root.pct(SystemStats.cpuUsage)
        }
        Ring {
            glyph: 0xF08AE
            label: "GPU"
            value: SystemStats.gpuUsage
            main: root.deg(SystemStats.gpuTemp)
            sub: root.pct(SystemStats.gpuUsage)
        }
        Ring {
            glyph: 0xF035B
            label: "RAM"
            value: SystemStats.ramUsage
            main: root.deg(SystemStats.ramTemp)
            sub: root.pct(SystemStats.ramUsage)
        }
        Ring {
            glyph: 0xF02CA
            label: "NVMe"
            value: SystemStats.nvmeTemp / 100
            main: root.deg(SystemStats.nvmeTemp)
            sub: root.diskBrand
            tint: Theme.secondary
        }
    }

    // ---------- Batería del mouse (4.6) ----------
    Column {
        id: mouseRow
        width: parent.width
        spacing: Theme.spacing.xs
        visible: MouseBattery.present

        readonly property color tint: MouseBattery.low ? Theme.error : Theme.primary
        readonly property real levelFrac: MouseBattery.known ? MouseBattery.level / 100 : 0
        readonly property bool asleep: MouseBattery.status === "asleep"

        // Ciclo de carga: de la 1 a la 9 se encienden y se quedan;
        // la 10.ª se enciende y parpadea ~3 s; vuelve a empezar.
        property int lit: 0
        property int hold: 0
        Timer {
            interval: 300
            repeat: true
            running: MouseBattery.charging && mouseRow.visible
            onTriggered: {
                if (mouseRow.lit < 9) {
                    mouseRow.lit++;
                } else if (mouseRow.lit === 9) {
                    mouseRow.lit = 10;
                    mouseRow.hold = 0;
                } else if (++mouseRow.hold >= 11) {
                    mouseRow.lit = 0;
                }
            }
            onRunningChanged: { mouseRow.lit = 0; mouseRow.hold = 0; }
        }

        // ----- Título y porcentaje -----
        Item {
            width: parent.width
            height: mousePct.height

            Row {
                anchors.verticalCenter: parent.verticalCenter
                spacing: 8

                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: String.fromCodePoint(0xF037D)          // mouse
                    font.family: Theme.font.icons
                    font.pixelSize: 16
                    color: mouseRow.tint
                }
                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: "MOUSE X3 · " + MouseBattery.statusText.toUpperCase()
                    font.family: Theme.font.ui
                    font.pixelSize: Theme.font.xs
                    font.letterSpacing: 0.6
                    color: Theme.surfaceVariantText
                }
            }
            Text {
                id: mousePct
                anchors.right: parent.right
                text: MouseBattery.charging ? "···"
                    : (MouseBattery.known ? MouseBattery.level + "%" : "–")
                font.family: Theme.font.clock
                font.pixelSize: Theme.font.md
                font.weight: Theme.font.bold
                color: mouseRow.tint
            }
        }

        // ----- Línea: mecha (en batería) o llamas (cargando) -----
        Item {
            width: parent.width
            height: 26

            // En batería: barra delgada que termina en el centro de la llama
            Item {
                id: wick
                anchors.fill: parent
                visible: !MouseBattery.charging

                readonly property int flameSize: 24
                readonly property int barH: 5
                // La barra va hasta el centro de la llama: al 100 % la
                // llama queda justo en la punta derecha
                readonly property real track: wick.width - wick.flameSize / 2
                property real fillW: wick.track * mouseRow.levelFrac
                Behavior on fillW {
                    NumberAnimation { duration: Theme.anim.normal; easing.type: Theme.anim.easing }
                }

                Rectangle {
                    id: wickTrack
                    anchors.bottom: parent.bottom
                    anchors.bottomMargin: 4
                    width: wick.track
                    height: wick.barH
                    radius: wick.barH / 2
                    color: Theme.alpha(mouseRow.tint, 0.14)

                    Rectangle {
                        width: wick.fillW
                        height: parent.height
                        radius: parent.radius
                        color: mouseRow.tint
                        opacity: mouseRow.asleep ? 0.35 : 0.6
                    }
                }

                RyuFlame {
                    size: wick.flameSize
                    x: Math.max(0, wick.fillW - width / 2)
                    anchors.bottom: parent.bottom
                    visible: MouseBattery.known
                    filled: !mouseRow.asleep
                    color: mouseRow.tint
                    flicker: MouseBattery.status === "battery"
                    alarm: MouseBattery.low
                    opacity: mouseRow.asleep ? 0.5 : 1
                }
            }

            // Cargando: 10 llamas, aprovechando el alto de la fila
            Item {
                id: flames
                anchors.fill: parent
                visible: MouseBattery.charging

                readonly property int small: 22
                readonly property int big: 26
                readonly property real stepX: (flames.width - flames.big) / 9

                // Parpadeo de la 10.ª
                property real blink: 1
                SequentialAnimation on blink {
                    running: mouseRow.lit === 10 && flames.visible
                    loops: Animation.Infinite
                    NumberAnimation { to: 0.25; duration: 250 }
                    NumberAnimation { to: 1; duration: 250 }
                }

                Repeater {
                    model: 10

                    delegate: RyuFlame {
                        id: fl
                        required property int index
                        readonly property bool tenth: fl.index === 9

                        size: fl.tenth ? flames.big : flames.small
                        x: fl.index * flames.stepX + (flames.big - fl.size) / 2
                        anchors.bottom: parent.bottom
                        filled: fl.tenth ? mouseRow.lit === 10 : fl.index < mouseRow.lit
                        color: fl.filled ? Theme.primary : Theme.outline
                        flicker: fl.filled
                        opacity: !fl.filled ? 0.7
                               : (fl.tenth ? flames.blink : 1)
                    }
                }
            }
        }
    }

    // ---------- Brillo del monitor ----------
    Column {
        width: parent.width
        spacing: Theme.spacing.xs
        visible: Brightness.available

        Item {
            width: parent.width
            height: briPct.height

            Row {
                anchors.verticalCenter: parent.verticalCenter
                spacing: 8

                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: String.fromCodePoint(0xF00DF)          // brillo
                    font.family: Theme.font.icons
                    font.pixelSize: 16
                    color: Theme.tertiary
                }
                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: "BRILLO"
                    font.family: Theme.font.ui
                    font.pixelSize: Theme.font.xs
                    font.letterSpacing: 0.6
                    color: Theme.surfaceVariantText
                }
            }
            Text {
                id: briPct
                anchors.right: parent.right
                text: Math.round(Brightness.value * 100) + "%"
                font.family: Theme.font.clock
                font.pixelSize: Theme.font.md
                font.weight: Theme.font.bold
                color: Theme.tertiary
            }
        }

        Item {
            id: briSlider
            width: parent.width
            height: 18

            function setFromX(x) { Brightness.setValue(x / briSlider.width); }

            Rectangle {
                anchors.verticalCenter: parent.verticalCenter
                width: parent.width
                height: 8
                radius: 4
                color: Theme.alpha(Theme.tertiary, 0.18)

                Rectangle {
                    width: parent.width * Brightness.value
                    height: parent.height
                    radius: 4
                    color: Theme.tertiary
                }
            }

            Rectangle {
                x: briSlider.width * Brightness.value - width / 2
                anchors.verticalCenter: parent.verticalCenter
                width: 18
                height: 18
                radius: 9
                color: Theme.clockText
                border.width: 2
                border.color: Theme.tertiary
            }

            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onPressed: mouse => briSlider.setFromX(mouse.x)
                onPositionChanged: mouse => { if (pressed) briSlider.setFromX(mouse.x); }
                onWheel: wheel => Brightness.change(wheel.angleDelta.y > 0 ? 0.05 : -0.05)
            }
        }
    }

    // ---------- Más consumo ----------
    Column {
        width: parent.width
        spacing: 4

        Row {
            width: parent.width
            leftPadding: 8
            rightPadding: 8

            Text {
                width: parent.width - 16 - 52 - 72
                text: "MÁS CONSUMO"
                font.family: Theme.font.ui
                font.pixelSize: Theme.font.xs
                font.letterSpacing: 0.6
                color: Theme.surfaceVariantText
            }
            Text {
                width: 52
                horizontalAlignment: Text.AlignRight
                text: "CPU"
                font.family: Theme.font.ui
                font.pixelSize: Theme.font.xs
                color: Theme.surfaceVariantText
            }
            Text {
                width: 72
                horizontalAlignment: Text.AlignRight
                text: "RAM"
                font.family: Theme.font.ui
                font.pixelSize: Theme.font.xs
                color: Theme.surfaceVariantText
            }
        }

        Repeater {
            model: root.topApps

            delegate: Rectangle {
                id: appRow
                required property var modelData

                width: root.width
                height: 28
                radius: Theme.radius.md
                color: Theme.alpha(Theme.primary, 0.06)

                Row {
                    anchors.fill: parent
                    leftPadding: 8
                    rightPadding: 8

                    Text {
                        width: parent.width - 16 - 52 - 72
                        anchors.verticalCenter: parent.verticalCenter
                        elide: Text.ElideRight
                        text: appRow.modelData.name
                        font.family: Theme.font.ui
                        font.pixelSize: Theme.font.sm
                        color: Theme.surfaceText
                    }
                    Text {
                        width: 52
                        anchors.verticalCenter: parent.verticalCenter
                        horizontalAlignment: Text.AlignRight
                        text: appRow.modelData.cpu
                        font.family: Theme.font.clock
                        font.pixelSize: Theme.font.sm
                        color: Theme.primary
                    }
                    Text {
                        width: 72
                        anchors.verticalCenter: parent.verticalCenter
                        horizontalAlignment: Text.AlignRight
                        text: appRow.modelData.ram
                        font.family: Theme.font.clock
                        font.pixelSize: Theme.font.sm
                        color: Theme.surfaceVariantText
                    }
                }
            }
        }
    }

    // ---------- Enlace al monitor ----------
    Text {
        anchors.right: parent.right
        text: "Monitor del sistema →"
        font.family: Theme.font.ui
        font.pixelSize: Theme.font.xs
        color: linkHover.hovered ? Theme.clockText : Theme.primary

        HoverHandler { id: linkHover; cursorShape: Qt.PointingHandCursor }
        TapHandler { onTapped: Quickshell.execDetached(["plasma-systemmonitor"]) }
    }
}