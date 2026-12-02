import QtQuick
import Quickshell
import Quickshell.Services.Pipewire
import Quickshell.Bluetooth
import qs.theme
import qs.services

// ============================================================
//  Ryu Shell · Indicadores del sistema
//  [Bandeja · Campana] · Pulso · Volumen · Bluetooth · Red · Logo
//  Fila en barras horizontales, columna en las verticales.
//
//  Grupo inicial (bandeja + campana): van juntos (solo los 4 px
//  de la flecha) y separados de Pulso leadGap px extra.
//  No son pestañas: en Marco vivo, al abrirse el menú, siguen
//  visibles y se corren hacia el inicio de la barra
//  (leadShift), empujados por las pestañas.
//
//  Campana (4.17): un poco más pequeña que los demás íconos
//  (bellSize), porque es un ícono relleno y se ve más pesada.
//    mouse encima   → abre el historial (se cierra al salir)
//    clic           → historial fijo hasta otro clic
//    clic derecho   → No molestar (campana tachada)
//    punto que late → hay notificaciones sin ver (color de error)
//
//  Al pasar el mouse por un ícono se emite
//  iconHovered("pul" | "vol" | "bt" | "net").
//  hoveredKey / iconsHovered dicen si el mouse sigue encima
//  de alguno de los 4 (el logo no cuenta).
//  Marco vivo: la barra los esconde (collapsed) y dibuja las
//  pestañas en su lugar.
//  Diseños flotantes (A, B, C): sale un panel aparte y los
//  íconos conservan sus acciones:
//    Pulso      clic  → Monitor del sistema de KDE
//    Volumen    rueda → sube/baja 5 %   ·  clic → silencio
//    Bluetooth  clic  → ajustes de Bluetooth de KDE
//    Red        clic  → ajustes de red de KDE
//  Logo (temporal, para pruebas):
//    clic izquierdo → siguiente diseño · clic derecho → posición
// ============================================================

Grid {
    id: root

    property bool vertical: false
    property bool collapsed: false          // íconos escondidos (menú abierto)
    property real leadShift: 0              // corrimiento del grupo inicial (≤ 0)
    readonly property int leadGap: 10       // separación extra entre campana y Pulso
    readonly property int bellSize: Theme.size.systemIcon - 7   // tamaño de la campana
    signal iconHovered(string key)

    property string hoveredKey: ""
    readonly property bool iconsHovered: root.hoveredKey !== ""

    readonly property Item logoItem: logo

    // Final de la campana (sin el corrimiento), medido dentro de los indicadores
    readonly property real leadEnd: root.vertical ? lead.y + bell.y + bell.height
                                                  : lead.x + bell.x + bell.width

    rows: root.vertical ? -1 : 1
    columns: root.vertical ? 1 : -1
    spacing: Theme.spacing.md
    horizontalItemAlignment: Grid.AlignHCenter
    verticalItemAlignment: Grid.AlignVCenter

    // ---------- Volumen (PipeWire) ----------
    readonly property PwNode sink: Pipewire.defaultAudioSink

    PwObjectTracker {
        objects: [root.sink]
    }

    readonly property bool sinkReady: root.sink !== null && root.sink.audio !== null
    readonly property real volume: root.sinkReady ? root.sink.audio.volume : 0
    readonly property bool muted: root.sinkReady ? root.sink.audio.muted : true

    readonly property int volumeGlyph: {
        if (!root.sinkReady || root.muted || root.volume <= 0) return 0xF0581;  // silencio
        if (root.volume < 0.34) return 0xF057F;                                 // bajo
        if (root.volume < 0.67) return 0xF0580;                                 // medio
        return 0xF057E;                                                         // alto
    }

    function changeVolume(step) {
        if (!root.sinkReady) return;
        const v = Math.max(0, Math.min(1, root.sink.audio.volume + step));
        root.sink.audio.volume = Math.round(v * 100) / 100;
        if (v > 0 && root.sink.audio.muted) root.sink.audio.muted = false;
    }

    function toggleMute() {
        if (root.sinkReady) root.sink.audio.muted = !root.sink.audio.muted;
    }

    // ---------- Bluetooth ----------
    readonly property var adapter: Bluetooth.defaultAdapter
    readonly property bool btOn: root.adapter !== null && root.adapter.enabled
    readonly property bool btConnected: {
        if (!root.btOn) return false;
        const list = Bluetooth.devices.values;
        for (let i = 0; i < list.length; i++) {
            if (list[i].connected) return true;
        }
        return false;
    }

    readonly property int btGlyph: !root.btOn ? 0xF00B2          // apagado
                                 : root.btConnected ? 0xF00B1    // conectado
                                 : 0xF00AF                       // encendido

    // ---------- Red ----------
    readonly property int netGlyph: Network.wiredConnected ? 0xF0317    // cable
                                  : Network.wifiConnected ? 0xF05A9     // Wi-Fi
                                  : 0xF0319                             // sin conexión

    // ---------- Sistema (pulso) ----------
    readonly property int sensorsGlyph: 0xF0430

    // ---------- Logo ----------
    readonly property string logoPath: "file://" + Quickshell.shellDir + "/assets/logo/ryu-logo.png"
    readonly property int boxSize: Theme.size.systemIcon + 4

    // ---------- Ícono base (clic, rueda, aviso y efecto al pasar) ----------
    component SysIcon: Item {
        id: icon

        property string key: ""
        property int glyph: 0
        property bool active: true
        signal clicked()
        signal wheelUp()
        signal wheelDown()

        width: Theme.size.systemIcon + 4
        height: Theme.size.systemIcon + 4

        opacity: root.collapsed ? 0 : 1
        enabled: !root.collapsed
        Behavior on opacity {
            NumberAnimation { duration: Theme.anim.fast; easing.type: Theme.anim.easing }
        }

        Text {
            anchors.centerIn: parent
            text: String.fromCodePoint(icon.glyph)
            font.family: Theme.font.icons
            font.pixelSize: Theme.size.systemIcon
            color: icon.active ? Theme.primary : Theme.alpha(Theme.outline, 0.7)
            scale: area.pressed ? 0.88 : (area.containsMouse ? 1.1 : 1.0)

            Behavior on color {
                ColorAnimation { duration: Theme.anim.normal; easing.type: Theme.anim.easing }
            }
            Behavior on scale {
                NumberAnimation { duration: Theme.anim.fast; easing.type: Theme.anim.easing }
            }
        }

        MouseArea {
            id: area
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onContainsMouseChanged: {
                if (containsMouse) {
                    root.hoveredKey = icon.key;
                    root.iconHovered(icon.key);
                } else if (root.hoveredKey === icon.key) {
                    root.hoveredKey = "";
                }
            }
            onClicked: icon.clicked()
            onWheel: wheel => {
                if (wheel.angleDelta.y > 0) icon.wheelUp();
                else if (wheel.angleDelta.y < 0) icon.wheelDown();
            }
        }
    }

    // ---------- Grupo inicial: bandeja + campana ----------
    Grid {
        id: lead

        rows: root.vertical ? -1 : 1
        columns: root.vertical ? 1 : -1
        spacing: 0
        horizontalItemAlignment: Grid.AlignHCenter
        verticalItemAlignment: Grid.AlignVCenter
        rightPadding: root.vertical ? 0 : root.leadGap
        bottomPadding: root.vertical ? root.leadGap : 0

        transform: Translate {
            x: root.vertical ? 0 : root.leadShift
            y: root.vertical ? root.leadShift : 0
        }

        // Bandeja (cajón)
        SystemTray {
            vertical: root.vertical
            collapsed: false
        }

        // Campana (notificaciones)
        Item {
            id: bell
            width: root.bellSize + 4
            height: root.bellSize + 4

            Text {
                anchors.centerIn: parent
                text: String.fromCodePoint(Notifications.dnd ? 0xF009B : 0xF009A)
                font.family: Theme.font.icons
                font.pixelSize: root.bellSize
                color: Notifications.dnd ? Theme.alpha(Theme.outline, 0.7) : Theme.primary
                scale: bellMouse.pressed ? 0.88
                     : (bellMouse.containsMouse || Notifications.historyPinned ? 1.1 : 1.0)

                Behavior on color {
                    ColorAnimation { duration: Theme.anim.normal; easing.type: Theme.anim.easing }
                }
                Behavior on scale {
                    NumberAnimation { duration: Theme.anim.fast; easing.type: Theme.anim.easing }
                }
            }

            // Aviso: punto con latido suave (color de error de matugen)
            Item {
                visible: Notifications.unread
                width: 6
                height: 6
                x: parent.width - width - 2
                y: 2

                Rectangle {
                    id: halo
                    anchors.centerIn: parent
                    width: 6
                    height: 6
                    radius: 3
                    color: Theme.error

                    property real t: 0
                    scale: 1 + halo.t * 1.4
                    opacity: 0.6 * (1 - halo.t)

                    NumberAnimation on t {
                        running: halo.visible
                        from: 0
                        to: 1
                        duration: 3000
                        loops: Animation.Infinite
                        easing.type: Easing.OutCubic
                    }
                }

                Rectangle {
                    anchors.fill: parent
                    radius: 3
                    color: Theme.error
                }
            }

            MouseArea {
                id: bellMouse
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                acceptedButtons: Qt.LeftButton | Qt.RightButton
                onContainsMouseChanged: Notifications.bellHovered = containsMouse
                onClicked: mouse => {
                    if (mouse.button === Qt.RightButton)
                        Notifications.toggleDnd();
                    else
                        Notifications.toggleHistory();
                }
            }
        }
    }

    // ---------- Íconos ----------
    SysIcon {
        key: "pul"
        glyph: root.sensorsGlyph
        onClicked: Quickshell.execDetached(["plasma-systemmonitor"])
    }

    SysIcon {
        key: "vol"
        glyph: root.volumeGlyph
        active: root.sinkReady && !root.muted
        onClicked: root.toggleMute()
        onWheelUp: root.changeVolume(0.05)
        onWheelDown: root.changeVolume(-0.05)
    }

    SysIcon {
        key: "bt"
        glyph: root.btGlyph
        active: root.btOn
        onClicked: Quickshell.execDetached(["kcmshell6", "kcm_bluetooth"])
    }

    SysIcon {
        key: "net"
        glyph: root.netGlyph
        active: Network.online
        onClicked: Quickshell.execDetached(["kcmshell6", "kcm_networkmanagement"])
    }

    // Logo de Ryu Shell (tal cual, con su círculo)
    Item {
        id: logo
        width: root.boxSize
        height: root.boxSize

        Image {
            anchors.fill: parent
            source: root.logoPath
            sourceSize.width: root.boxSize * 3
            sourceSize.height: root.boxSize * 3
            fillMode: Image.PreserveAspectFit
            smooth: true
            mipmap: true
            scale: logoMouse.pressed ? 0.88 : (logoMouse.containsMouse ? 1.1 : 1.0)

            Behavior on scale {
                NumberAnimation { duration: Theme.anim.fast; easing.type: Theme.anim.easing }
            }
        }

        MouseArea {
            id: logoMouse
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            acceptedButtons: Qt.LeftButton | Qt.RightButton

            onClicked: mouse => {
                if (mouse.button === Qt.RightButton)
                    Theme.nextPosition();
                else
                    Theme.nextDesign();
            }
        }
    }
}