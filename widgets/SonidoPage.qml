import QtQuick
import Quickshell
import Quickshell.Services.Pipewire
import qs.theme
import qs.services

// ============================================================
//  Ryu Shell · Pestaña "Sonido" del menú
//  Arriba: dispositivos de salida (clic = usar ese).
//  Grupos con el mismo patrón por fila (SoundLevelRow):
//    ícono + nombre ............ %   (NumStyle.level)
//    barra de nivel (RyuLevelBar)
//    SALIDA        → dispositivo de salida en uso
//    APLICACIONES  → cada app que suena (clic en ícono = silencio)
//    ENTRADA       → micrófono en uso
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

    // Nombre de una app (Spotify, Opera…)
    function appName(n) {
        if (!n) return "";
        const p = n.properties || {};
        const t = p["application.name"] || n.description || n.name || "";
        return t.charAt(0).toUpperCase() + t.slice(1);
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

    // ---------- SALIDA ----------
    Column {
        width: parent.width
        spacing: Theme.spacing.sm

        Text {
            text: "SALIDA"
            font.family: Theme.font.ui
            font.pixelSize: Theme.font.xs
            font.letterSpacing: 0.6
            color: Theme.surfaceVariantText
        }

        SoundLevelRow {
            width: parent.width
            node: root.sink
            tint: Theme.primary
            glyph: 0xF057E                          // parlante
            name: root.nodeName(root.sink)
            onIconTapped: if (root.sink && root.sink.audio) root.sink.audio.muted = !root.sink.audio.muted
        }
    }

    // ---------- APLICACIONES (solo las que suenan) ----------
    Column {
        width: parent.width
        spacing: Theme.spacing.sm
        visible: AppAudio.apps.length > 0

        Text {
            text: "APLICACIONES"
            font.family: Theme.font.ui
            font.pixelSize: Theme.font.xs
            font.letterSpacing: 0.6
            color: Theme.surfaceVariantText
        }

        Repeater {
            model: AppAudio.apps

            delegate: SoundLevelRow {
                id: appRow
                required property var modelData

                width: root.width
                node: appRow.modelData
                tint: Theme.primary
                iconSource: Quickshell.iconPath(AppAudio.iconFor(appRow.modelData), true)
                name: root.appName(appRow.modelData)
                onIconTapped: AppAudio.toggleMute(appRow.modelData)
            }
        }
    }

    // ---------- ENTRADA ----------
    Column {
        width: parent.width
        spacing: Theme.spacing.sm

        Text {
            text: "ENTRADA"
            font.family: Theme.font.ui
            font.pixelSize: Theme.font.xs
            font.letterSpacing: 0.6
            color: Theme.surfaceVariantText
        }

        SoundLevelRow {
            width: parent.width
            node: root.source
            tint: Theme.secondary
            glyph: 0xF036C                          // micrófono
            name: root.nodeName(root.source)
            onIconTapped: if (root.source && root.source.audio) root.source.audio.muted = !root.source.audio.muted
        }
    }

    // ---------- Silenciar · Ajustes ----------
    Item {
        width: parent.width
        height: muteBtn.height

        Rectangle {
            id: muteBtn
            readonly property bool muted: root.sink !== null && root.sink.audio !== null && root.sink.audio.muted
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
            TapHandler { onTapped: if (root.sink && root.sink.audio) root.sink.audio.muted = !root.sink.audio.muted }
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
