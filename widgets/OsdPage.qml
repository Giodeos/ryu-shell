import QtQuick
import Quickshell
import qs.theme
import qs.services

// ============================================================
//  Ryu Shell · Contenido del aviso en pantalla (OSD)
//  Tres barras verticales juntas:
//    Volumen (primary) · Micrófono (secondary) · Brillo (tertiary)
//  La que cambió se ve completa; las otras, atenuadas.
//  · Rueda sobre una barra → sube/baja 5 %.
//  · Clic o arrastre sobre la barra → pone ese nivel.
//  · Clic en el ícono de volumen o micrófono → silencio.
//  Brillo solo aparece si KDE controla el monitor (DDC/CI).
// ============================================================

Row {
    id: root

    spacing: Theme.spacing.sm

    readonly property int barLength: 150
    readonly property int colWidth: 46

    component VBar: Item {
        id: bar

        property real value: 0
        property bool muted: false
        property bool active: false
        property color tint: Theme.primary
        property int glyph: 0
        property string iconSource: ""
        signal setTo(real v)
        signal iconTapped()

        width: root.colWidth
        height: col.implicitHeight
        opacity: bar.active || barHover.hovered ? 1 : 0.55
        Behavior on opacity { NumberAnimation { duration: Theme.anim.normal; easing.type: Theme.anim.easing } }

        HoverHandler { id: barHover }

        // Rueda en cualquier parte de la columna
        WheelHandler {
            acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
            onWheel: event => bar.setTo(bar.value + (event.angleDelta.y > 0 ? 0.05 : -0.05))
        }

        Column {
            id: col
            width: parent.width
            spacing: Theme.spacing.sm

            // Porcentaje
            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: bar.muted ? "—" : Math.round(bar.value * 100) + "%"
                font.family: Theme.font.clock
                font.pixelSize: Theme.font.sm
                font.weight: Theme.font.bold
                color: bar.active ? bar.tint : Theme.surfaceText
            }

            // Barra vertical (se llena de abajo hacia arriba)
            Item {
                id: track
                anchors.horizontalCenter: parent.horizontalCenter
                width: 22
                height: root.barLength

                Rectangle {
                    anchors.horizontalCenter: parent.horizontalCenter
                    width: 10
                    height: parent.height
                    radius: width / 2
                    color: Theme.alpha(bar.tint, 0.18)

                    Rectangle {
                        anchors.bottom: parent.bottom
                        width: parent.width
                        height: Math.max(parent.width, parent.height * bar.value)
                        visible: bar.value > 0
                        radius: width / 2
                        color: bar.muted ? Theme.alpha(bar.tint, 0.35) : bar.tint
                        Behavior on height { NumberAnimation { duration: Theme.anim.fast; easing.type: Theme.anim.easing } }
                    }
                }

                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    function setFromY(y) { bar.setTo(1 - y / track.height); }
                    onPressed: mouse => setFromY(mouse.y)
                    onPositionChanged: mouse => { if (pressed) setFromY(mouse.y); }
                }
            }

            // Ícono (glifo, o el ícono de una aplicación)
            Item {
                anchors.horizontalCenter: parent.horizontalCenter
                width: Math.max(Theme.size.panelIcon, iconText.implicitWidth)
                height: iconText.implicitHeight

                Text {
                    id: iconText
                    anchors.centerIn: parent
                    visible: bar.iconSource === ""
                    text: String.fromCodePoint(bar.glyph)
                    font.family: Theme.font.icons
                    font.pixelSize: Theme.size.panelIcon
                    color: bar.active ? bar.tint : Theme.surfaceVariantText
                }

                Image {
                    anchors.centerIn: parent
                    width: Theme.size.panelIcon
                    height: Theme.size.panelIcon
                    visible: bar.iconSource !== ""
                    source: bar.iconSource
                    sourceSize.width: 64
                    sourceSize.height: 64
                    fillMode: Image.PreserveAspectFit
                    smooth: true
                    opacity: bar.muted ? 0.35 : 1
                }

                HoverHandler { cursorShape: Qt.PointingHandCursor }
                TapHandler { onTapped: bar.iconTapped() }
            }
        }
    }

    // ---------- Volumen ----------
    VBar {
        id: volBar
        value: Osd.volume
        muted: Osd.muted
        active: Osd.kind === "vol"
        tint: Theme.primary
        glyph: {
            if (Osd.muted || Osd.volume <= 0) return 0xF0581;
            if (Osd.volume < 0.34) return 0xF057F;
            if (Osd.volume < 0.67) return 0xF0580;
            return 0xF057E;
        }
        onSetTo: v => Osd.setVolume(v)
        onIconTapped: Osd.toggleMute()
    }

    // ---------- Micrófono ----------
    VBar {
        value: Osd.mic
        muted: Osd.micMuted
        active: Osd.kind === "mic"
        tint: Theme.secondary
        glyph: Osd.micMuted ? 0xF036D : 0xF036C
        onSetTo: v => Osd.setMic(v)
        onIconTapped: Osd.toggleMicMute()
    }

    // ---------- Brillo ----------
    VBar {
        visible: Osd.brightnessReady
        value: Osd.brightness
        active: Osd.kind === "bri"
        tint: Theme.tertiary
        glyph: Osd.brightness < 0.34 ? 0xF00DE : Osd.brightness < 0.67 ? 0xF00DF : 0xF00E0
        onSetTo: v => Osd.setBrightness(v)
    }

    // ---------- Aplicaciones (solo las que suenan) ----------
    Rectangle {
        visible: AppAudio.apps.length > 0
        width: 1
        height: volBar.height
        color: Theme.alpha(Theme.surfaceVariantText, 0.3)
    }

    Repeater {
        model: AppAudio.apps

        delegate: VBar {
            id: appBar
            required property var modelData
            readonly property var nodeAudio: appBar.modelData.audio

            value: appBar.nodeAudio ? Math.min(1, appBar.nodeAudio.volume) : 0
            muted: appBar.nodeAudio ? appBar.nodeAudio.muted : false
            tint: Theme.primary
            iconSource: Quickshell.iconPath(AppAudio.iconFor(appBar.modelData), true)
            onSetTo: v => AppAudio.setVolume(appBar.modelData, v)
            onIconTapped: AppAudio.toggleMute(appBar.modelData)
        }
    }
}
