import QtQuick
import Quickshell
import Quickshell.Services.Pipewire
import qs.theme
import qs.services

// ============================================================
//  Ryu Shell · Pestaña "Sonido" del menú
//  Salida: volumen (arrastrar o rueda) y lista de dispositivos
//  de salida (clic = usar ese). Micrófono: volumen.
//  Silenciar / Quitar silencio · Ajustes de sonido de KDE.
// ============================================================

Column {
    id: root

    spacing: Theme.spacing.md

    // Mientras esta pestaña está abierta no sale el aviso en pantalla
    Component.onCompleted: Osd.menuUsers++
    Component.onDestruction: Osd.menuUsers--

    // ---------- Nodos de PipeWire ----------
    readonly property PwNode sink: Pipewire.defaultAudioSink
    readonly property PwNode source: Pipewire.defaultAudioSource

    PwObjectTracker {
        objects: [root.sink, root.source]
    }

    // Salidas de audio reales (no las de cada programa)
    readonly property var sinks: Pipewire.nodes.values.filter(n => n.isSink && !n.isStream && n.audio)

    function nodeName(n) {
        if (!n) return "";
        return n.nickname || n.description || n.name;
    }

    // ---------- Barra de volumen ----------
    component VolumeSlider: Item {
        id: slider

        property PwNode node: null
        property color tint: Theme.primary
        property int thickness: 8
        readonly property bool ready: slider.node !== null && slider.node.audio !== null
        readonly property real value: slider.ready ? Math.min(1, slider.node.audio.volume) : 0

        function setFromX(x) {
            if (!slider.ready) return;
            const v = Math.max(0, Math.min(1, x / slider.width));
            slider.node.audio.volume = Math.round(v * 100) / 100;
            if (v > 0 && slider.node.audio.muted) slider.node.audio.muted = false;
        }

        width: parent ? parent.width : 200
        height: 18

        Rectangle {
            anchors.verticalCenter: parent.verticalCenter
            width: parent.width
            height: slider.thickness
            radius: height / 2
            color: Theme.alpha(slider.tint, 0.18)

            Rectangle {
                width: parent.width * slider.value
                height: parent.height
                radius: height / 2
                color: slider.tint
            }
        }

        Rectangle {
            x: slider.width * slider.value - width / 2
            anchors.verticalCenter: parent.verticalCenter
            width: 18
            height: 18
            radius: 9
            color: Theme.clockText
            border.width: 2
            border.color: slider.tint
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onPressed: mouse => slider.setFromX(mouse.x)
            onPositionChanged: mouse => { if (pressed) slider.setFromX(mouse.x); }
            onWheel: wheel => {
                if (!slider.ready) return;
                const step = wheel.angleDelta.y > 0 ? 0.05 : -0.05;
                slider.setFromX((slider.value + step) * slider.width);
            }
        }
    }

    // ---------- Dispositivos de salida ----------
    Column {
        width: parent.width
        spacing: 2

        Repeater {
            model: root.sinks

            delegate: Rectangle {
                id: dev
                required property var modelData
                readonly property bool isCurrent: root.sink === dev.modelData

                width: root.width
                height: 30
                radius: Theme.radius.md
                color: dev.isCurrent ? Theme.alpha(Theme.primary, 0.16)
                     : devHover.hovered ? Theme.alpha(Theme.primary, 0.08)
                     : "transparent"

                Row {
                    anchors.fill: parent
                    anchors.leftMargin: 10
                    anchors.rightMargin: 10
                    spacing: 10

                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        width: 16
                        text: dev.isCurrent ? String.fromCodePoint(0xF012C) : ""     // ✓
                        font.family: Theme.font.icons
                        font.pixelSize: 16
                        color: Theme.primary
                    }
                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        width: parent.width - 26
                        elide: Text.ElideRight
                        text: root.nodeName(dev.modelData)
                        font.family: Theme.font.ui
                        font.pixelSize: Theme.font.sm
                        color: dev.isCurrent ? Theme.clockText : Theme.surfaceText
                    }
                }

                HoverHandler { id: devHover; cursorShape: Qt.PointingHandCursor }
                TapHandler { onTapped: Pipewire.preferredDefaultAudioSink = dev.modelData }
            }
        }
    }

    // ---------- Salida ----------
    Column {
        width: parent.width
        spacing: Theme.spacing.sm

        Item {
            width: parent.width
            height: outPct.height

            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: "Salida"
                font.family: Theme.font.ui
                font.pixelSize: Theme.font.sm
                color: Theme.surfaceVariantText
            }
            Text {
                id: outPct
                anchors.right: parent.right
                text: outSlider.ready && root.sink.audio.muted ? "Silencio"
                    : Math.round(outSlider.value * 100) + "%"
                font.family: Theme.font.clock
                font.pixelSize: Theme.font.lg
                font.weight: Theme.font.bold
                color: Theme.primary
            }
        }

        VolumeSlider {
            id: outSlider
            node: root.sink
        }
    }

    // ---------- Aplicaciones (solo las que suenan) ----------
    Column {
        width: parent.width
        spacing: Theme.spacing.sm
        visible: AppAudio.apps.length > 0

        Text {
            text: "Aplicaciones"
            font.family: Theme.font.ui
            font.pixelSize: Theme.font.sm
            color: Theme.surfaceVariantText
        }

        Repeater {
            model: AppAudio.apps

            delegate: Item {
                id: appRow
                required property var modelData
                readonly property var nodeAudio: appRow.modelData.audio

                width: root.width
                height: 26

                Image {
                    id: appIcon
                    anchors.left: parent.left
                    anchors.verticalCenter: parent.verticalCenter
                    width: 20
                    height: 20
                    source: Quickshell.iconPath(AppAudio.iconFor(appRow.modelData), true)
                    sourceSize.width: 64
                    sourceSize.height: 64
                    fillMode: Image.PreserveAspectFit
                    smooth: true
                    opacity: appRow.nodeAudio && appRow.nodeAudio.muted ? 0.35 : 1

                    HoverHandler { cursorShape: Qt.PointingHandCursor }
                    TapHandler { onTapped: AppAudio.toggleMute(appRow.modelData) }
                }

                Item {
                    anchors.left: appIcon.right
                    anchors.leftMargin: 10
                    anchors.right: appPct.left
                    anchors.rightMargin: 10
                    anchors.verticalCenter: parent.verticalCenter
                    height: 18

                    VolumeSlider {
                        width: parent.width
                        node: appRow.modelData
                        thickness: 6
                    }
                }

                Text {
                    id: appPct
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    width: 40
                    horizontalAlignment: Text.AlignRight
                    text: appRow.nodeAudio && appRow.nodeAudio.muted ? "—"
                        : Math.round((appRow.nodeAudio ? Math.min(1, appRow.nodeAudio.volume) : 0) * 100) + "%"
                    font.family: Theme.font.clock
                    font.pixelSize: Theme.font.sm
                    font.weight: Theme.font.bold
                    color: Theme.primary
                }
            }
        }
    }

    // ---------- Micrófono ----------
    Column {
        width: parent.width
        spacing: Theme.spacing.sm

        Item {
            width: parent.width
            height: micPct.height

            Row {
                anchors.verticalCenter: parent.verticalCenter
                spacing: 8

                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: String.fromCodePoint(0xF036C)          // micrófono
                    font.family: Theme.font.icons
                    font.pixelSize: 16
                    color: Theme.surfaceVariantText
                }
                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    width: root.width - 90
                    elide: Text.ElideRight
                    text: "Micrófono · " + root.nodeName(root.source)
                    font.family: Theme.font.ui
                    font.pixelSize: Theme.font.sm
                    color: Theme.surfaceVariantText
                }
            }
            Text {
                id: micPct
                anchors.right: parent.right
                text: Math.round(micSlider.value * 100) + "%"
                font.family: Theme.font.clock
                font.pixelSize: Theme.font.md
                font.weight: Theme.font.bold
                color: Theme.primary
            }
        }

        VolumeSlider {
            id: micSlider
            node: root.source
            tint: Theme.secondary
            thickness: 6
        }
    }

    // ---------- Silenciar · Ajustes ----------
    Item {
        width: parent.width
        height: muteBtn.height

        Rectangle {
            id: muteBtn
            readonly property bool muted: outSlider.ready && root.sink.audio.muted
            width: muteText.implicitWidth + 24
            height: 26
            radius: 13
            color: muteHover.hovered ? Theme.alpha(Theme.primary, 0.2) : Theme.alpha(Theme.primary, 0.12)
            border.width: 1
            border.color: Theme.alpha(Theme.primary, 0.4)

            Text {
                id: muteText
                anchors.centerIn: parent
                text: muteBtn.muted ? "Quitar silencio" : "Silenciar"
                font.family: Theme.font.ui
                font.pixelSize: Theme.font.xs
                color: Theme.surfaceText
            }

            HoverHandler { id: muteHover; cursorShape: Qt.PointingHandCursor }
            TapHandler { onTapped: if (outSlider.ready) root.sink.audio.muted = !root.sink.audio.muted }
        }

        Text {
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            text: "Ajustes de KDE →"
            font.family: Theme.font.ui
            font.pixelSize: Theme.font.xs
            color: setHover.hovered ? Theme.clockText : Theme.primary

            HoverHandler { id: setHover; cursorShape: Qt.PointingHandCursor }
            TapHandler { onTapped: Quickshell.execDetached(["kcmshell6", "kcm_pulseaudio"]) }
        }
    }
}