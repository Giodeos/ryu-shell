pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.theme
import qs.services

// ============================================================
//  Ryu Shell · Globos de notificación (diseños flotantes A, B, C)
//  Capa a pantalla completa, transparente y sin bloquear el
//  mouse fuera de los globos (mismo método que HoverPopup).
//  Los globos van al lado derecho de la pantalla principal,
//  separados del borde y de la barra lo mismo que la barra del
//  monitor (bar.gap).
//  · KDE corre la capa lo que ocupa la barra cuando está arriba
//    o a la izquierda; ese corrimiento se descuenta (offX/offY).
//  Arriba el historial (si está abierto) y debajo los globos.
//  Ambos se forman con hexágonos desde la esquina de arriba a
//  la derecha. Mouse sobre el historial → sigue abierto.
// ============================================================

PanelWindow {
    id: root

    required property var modelData
    screen: modelData

    readonly property string pos: Theme.barPosition
    readonly property int gap: Theme.size.barGap
    readonly property int edge: root.gap + Theme.size.barHeight    // borde de la barra, medido desde el monitor

    // Corrimiento que aplica KDE a la capa (barra arriba o a la izquierda)
    readonly property int offX: root.pos === "left" ? root.edge : 0
    readonly property int offY: root.pos === "top" ? root.edge : 0

    // Posición de la columna, medida desde el monitor
    readonly property real screenX: root.modelData.width - Notifications.cardWidth
                                    - (root.pos === "right" ? root.edge + root.gap : root.gap)
    readonly property real screenY: root.pos === "top" ? root.edge + root.gap : root.gap

    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }

    exclusionMode: ExclusionMode.Ignore
    color: "transparent"
    visible: Notifications.popupCount > 0 || Notifications.historyOpen || hist.form > 0

    mask: Region { item: column }

    WlrLayershell.namespace: "ryu-notifications"
    WlrLayershell.layer: WlrLayer.Top
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None

    Component.onDestruction: Notifications.historyHovered = false

    Column {
        id: column
        x: Math.round(root.screenX - root.offX)
        y: Math.round(root.screenY - root.offY)
        width: Notifications.cardWidth

        // ---------- Historial ----------
        Item {
            id: hist
            width: parent.width

            property real form: 0
            readonly property int pad: Theme.spacing.md
            readonly property real reveal: Math.max(0, Math.min(1, (hist.form - 0.35) / 0.45))
            readonly property real fullHeight: histPage.implicitHeight + hist.pad * 2

            height: hist.form > 0 ? Math.round(hist.fullHeight + Theme.spacing.sm) : 0
            visible: hist.form > 0

            NumberAnimation {
                id: histAnim
                target: hist
                property: "form"
                easing.type: Easing.Linear
            }

            Connections {
                target: Notifications
                function onHistoryOpenChanged() {
                    const open = Notifications.historyOpen;
                    histAnim.stop();
                    histAnim.to = open ? 1 : 0;
                    histAnim.duration = Math.max(1, Math.round(Math.abs(histAnim.to - hist.form) * (open ? 1200 : 600)));
                    histAnim.start();
                }
            }

            Item {
                width: parent.width
                height: hist.fullHeight

                HoverHandler {
                    onHoveredChanged: Notifications.historyHovered = hovered
                }

                Rectangle {
                    anchors.fill: parent
                    radius: Theme.radius.lg
                    color: Theme.panelBackground
                    border.width: Theme.borderWidth
                    border.color: Theme.barBorder
                    opacity: hist.reveal
                }

                NotificationHistory {
                    id: histPage
                    x: hist.pad
                    y: hist.pad
                    opacity: hist.reveal
                }

                HexForm {
                    anchors.fill: parent
                    form: hist.form
                }
            }
        }

        // ---------- Globos ----------
        Repeater {
            model: Notifications.popups

            NotificationCard {
                required property var modelData
                notif: modelData
                framed: true
                gap: Theme.spacing.sm
            }
        }
    }
}