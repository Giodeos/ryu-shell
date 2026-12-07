pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Widgets
import qs.theme
import qs.services

// ============================================================
//  Ryu Shell · Overview de escritorios (Super+Tab)
//  10 escritorios en 2 filas pegadas, con el mapa de sus
//  ventanas, y una fila inferior para las minimizadas.
//  Sale desde debajo de la barra (Marco vivo).
//  Flechas: moverse · Enter o clic: traer al frente
//  1 a 0: mandar la ventana a ese escritorio · M: minimizar
//  Esc o clic fuera: cerrar
// ============================================================

PanelWindow {
    id: root

    screen: Quickshell.screens.find(s => s.name === Overview.screenName) ?? Quickshell.screens[0]

    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }

    exclusionMode: ExclusionMode.Ignore
    color: "transparent"
    visible: root.fade > 0

    WlrLayershell.namespace: "dock"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: Overview.shown ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

    // Medidas proporcionales a la pantalla
    readonly property real u: Math.min(root.width, root.height) / 1440
    readonly property real gap: 6 * root.u
    readonly property real contentW: root.width * 0.7
    readonly property real tileW: (root.contentW - 4 * root.gap) / 5
    readonly property real tileH: root.tileW * 9 / 16
    readonly property real slotW: (root.contentW - 9 * root.gap) / 10

    // Lado de la barra: de ahí sale el overview
    readonly property string pos: Theme.barPosition
    readonly property real edge: Theme.size.barHeight
    readonly property real dx: root.pos === "left" ? -1 : (root.pos === "right" ? 1 : 0)
    readonly property real dy: root.pos === "top" ? -1 : (root.pos === "bottom" ? 1 : 0)

    property real fade: Overview.shown && Theme.barDesign !== "marco" ? 1 : 0
    Behavior on fade {
        NumberAnimation {
            duration: Theme.anim.slow
            easing.type: Theme.anim.easing
        }
    }

    // ---------- Selección ----------
    property string selectedId: ""

    readonly property var items: {
        const r = [];
        for (let n = 1; n <= 10; n++) {
            for (const w of Overview.onDesktop(n)) r.push(w);
        }
        for (const w of Overview.minimized()) r.push(w);
        return r;
    }
    readonly property int selectedIndex: root.items.findIndex(w => w.id === root.selectedId)
    readonly property var selectedWindow: root.selectedIndex >= 0 ? root.items[root.selectedIndex] : null

    function step(d) {
        const n = root.items.length;
        if (n === 0) return;
        const i = root.selectedIndex < 0 ? 0 : (root.selectedIndex + d + n) % n;
        root.selectedId = root.items[i].id;
    }

    function activate() {
        if (!root.selectedWindow) return;
        Overview.act("activate", root.selectedId, 0);
        Overview.close();
    }

    function iconFor(app) {
        const e = DesktopEntries.heuristicLookup(app);
        const name = e ? e.icon : app.toLowerCase();
        return Quickshell.iconPath(name, true) || Quickshell.iconPath("application-x-executable");
    }

    Connections {
        target: Overview
        function onShownChanged() {
            if (Overview.shown) {
                root.selectedId = root.items.length > 0 ? root.items[0].id : "";
                keys.forceActiveFocus();
            }
        }
    }

    // ---------- Fondo: velo suave, clic fuera cierra ----------
    Rectangle {
        anchors.fill: parent
        color: Theme.alpha(Theme.background, 0.8)
        opacity: root.fade

        MouseArea {
            anchors.fill: parent
            onClicked: Overview.close()
        }
    }

    // ---------- Teclado ----------
    Item {
        id: keys
        focus: true
        Keys.onPressed: event => {
            const k = event.key;
            if (k === Qt.Key_Escape)
                Overview.close();
            else if (k === Qt.Key_Left || k === Qt.Key_Up)
                root.step(-1);
            else if (k === Qt.Key_Right || k === Qt.Key_Down)
                root.step(1);
            else if (k === Qt.Key_Return || k === Qt.Key_Enter)
                root.activate();
            else if (k === Qt.Key_M && root.selectedWindow)
                Overview.act("minimize", root.selectedId, 0);
            else if (k >= Qt.Key_0 && k <= Qt.Key_9 && root.selectedWindow)
                Overview.act("move", root.selectedId, k === Qt.Key_0 ? 10 : k - Qt.Key_0);
        }
    }

    // ---------- Contenido (se recorta en el borde de la barra) ----------
    Item {
        id: clipper
        anchors.fill: parent
        anchors.topMargin: root.pos === "top" ? root.edge : 0
        anchors.bottomMargin: root.pos === "bottom" ? root.edge : 0
        anchors.leftMargin: root.pos === "left" ? root.edge : 0
        anchors.rightMargin: root.pos === "right" ? root.edge : 0
        clip: true

        Column {
            id: content
            anchors.centerIn: parent
            width: root.contentW
            spacing: root.gap
            opacity: Math.min(1, root.fade * 3)

            transform: Translate {
                x: (1 - root.fade) * root.dx * (clipper.width / 2 + content.width / 2)
                y: (1 - root.fade) * root.dy * (clipper.height / 2 + content.height / 2)
            }

            // Escritorios 1 a 10, en 2 filas pegadas
            Grid {
                columns: 5
                spacing: root.gap

                Repeater {
                    model: 10

                    Rectangle {
                        id: tile
                        required property int index
                        readonly property var wins: Overview.onDesktop(tile.index + 1)

                        width: root.tileW
                        height: root.tileH
                        radius: Theme.radius.md * root.u
                        color: Theme.alpha(Theme.surfaceContainer, 0.92)
                        border.width: 1
                        border.color: Theme.outlineVariant

                        Text {
                            x: 7 * root.u
                            y: 4 * root.u
                            text: tile.index + 1
                            color: Theme.surfaceVariantText
                            font.family: Theme.font.ui
                            font.pixelSize: 12 * root.u
                        }

                        Repeater {
                            model: tile.wins

                            Rectangle {
                                id: win
                                required property var modelData
                                readonly property bool sel: win.modelData.id === root.selectedId

                                x: win.modelData.x / win.modelData.pan * tile.width
                                y: win.modelData.y / win.modelData.pal * tile.height
                                width: win.modelData.an / win.modelData.pan * tile.width
                                height: win.modelData.al / win.modelData.pal * tile.height
                                radius: 4 * root.u
                                color: win.sel ? Theme.alpha(Theme.primary, 0.25) : Theme.alpha(Theme.surfaceContainerHighest, 0.9)
                                border.width: win.sel ? 2 : 1
                                border.color: win.sel ? Theme.primary : Theme.outline

                                Column {
                                    anchors.centerIn: parent
                                    spacing: 2 * root.u

                                    IconImage {
                                        anchors.horizontalCenter: parent.horizontalCenter
                                        width: Math.max(12, Math.min(win.width, win.height) * 0.45)
                                        height: width
                                        source: root.iconFor(win.modelData.app)
                                    }

                                    Text {
                                        visible: win.sel
                                        width: win.width - 8 * root.u
                                        horizontalAlignment: Text.AlignHCenter
                                        elide: Text.ElideRight
                                        text: win.modelData.titulo
                                        color: Theme.surfaceText
                                        font.family: Theme.font.ui
                                        font.pixelSize: 10 * root.u
                                    }
                                }

                                MouseArea {
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    onEntered: root.selectedId = win.modelData.id
                                    onClicked: root.activate()
                                }
                            }
                        }
                    }
                }
            }

            // Título completo de la ventana seleccionada
            Text {
                width: parent.width
                horizontalAlignment: Text.AlignHCenter
                elide: Text.ElideRight
                text: root.selectedWindow ? root.selectedWindow.titulo : ""
                color: Theme.surfaceText
                font.family: Theme.font.ui
                font.pixelSize: 15 * root.u
            }

            // Fila de minimizadas: 10 casillas
            Row {
                spacing: root.gap

                Repeater {
                    model: 10

                    Rectangle {
                        id: slot
                        required property int index
                        readonly property var win: Overview.minimized()[slot.index] ?? null
                        readonly property bool sel: slot.win !== null && slot.win.id === root.selectedId

                        width: root.slotW
                        height: root.slotW * 0.7
                        radius: Theme.radius.md * root.u
                        color: slot.win ? Theme.alpha(Theme.surfaceContainerHigh, 0.92) : "transparent"
                        border.width: slot.sel ? 2 : 1
                        border.color: slot.sel ? Theme.primary : Theme.outlineVariant

                        IconImage {
                            visible: slot.win !== null
                            anchors.centerIn: parent
                            width: parent.height * 0.6
                            height: width
                            source: slot.win ? root.iconFor(slot.win.app) : ""
                        }

                        MouseArea {
                            anchors.fill: parent
                            enabled: slot.win !== null
                            hoverEnabled: true
                            onEntered: root.selectedId = slot.win.id
                            onClicked: root.activate()
                        }
                    }
                }
            }
        }
    }
}
