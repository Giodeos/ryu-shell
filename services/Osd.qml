pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Services.Pipewire

// ============================================================
//  Ryu Shell · Avisos en pantalla (OSD) · estado
//  Tres barras: volumen, micrófono y brillo.
//  · Sale al cambiar cualquiera de los tres (perilla, teclas,
//    rueda, otra app…); "kind" dice cuál cambió (se resalta).
//  · Se oculta 2 s después del último cambio; con el mouse
//    encima se queda.
//  · No sale mientras la pestaña Sonido o Sistema del menú
//    está abierta (ahí ya se ve el valor): menuUsers.
//  · Los primeros 2 s de la shell no muestra nada (lecturas
//    iniciales).
// ============================================================

Singleton {
    id: root

    // ---------- Audio (PipeWire) ----------
    readonly property PwNode sink: Pipewire.defaultAudioSink
    readonly property PwNode source: Pipewire.defaultAudioSource

    PwObjectTracker {
        objects: [root.sink, root.source]
    }

    readonly property bool sinkReady: root.sink !== null && root.sink.audio !== null
    readonly property bool sourceReady: root.source !== null && root.source.audio !== null

    readonly property real volume: root.sinkReady ? Math.min(1, root.sink.audio.volume) : 0
    readonly property bool muted: root.sinkReady ? root.sink.audio.muted : true
    readonly property real mic: root.sourceReady ? Math.min(1, root.source.audio.volume) : 0
    readonly property bool micMuted: root.sourceReady ? root.source.audio.muted : true
    readonly property real brightness: Brightness.value
    readonly property bool brightnessReady: Brightness.available

    // ---------- Estado del aviso ----------
    property bool shown: false
    property string kind: "vol"          // vol | mic | bri
    property bool hovered: false
    property int menuUsers: 0            // pestañas Sonido/Sistema abiertas
    property bool ready: false

    readonly property int hideDelay: 2000

    Timer {
        interval: 2000
        running: true
        onTriggered: root.ready = true
    }

    function show(k) {
        if (!root.ready || root.menuUsers > 0) return;
        root.kind = k;
        root.shown = true;
        hideTimer.restart();
    }

    Timer {
        id: hideTimer
        interval: root.hideDelay
        onTriggered: if (!root.hovered) root.shown = false
    }

    onHoveredChanged: if (!root.hovered && root.shown) hideTimer.restart()
    onMenuUsersChanged: if (root.menuUsers > 0) root.shown = false

    onVolumeChanged: root.show("vol")
    onMutedChanged: root.show("vol")
    onMicChanged: root.show("mic")
    onMicMutedChanged: root.show("mic")
    onBrightnessChanged: root.show("bri")

    // ---------- Acciones (rueda y clic sobre el aviso) ----------
    function setVolume(v) {
        if (!root.sinkReady) return;
        v = Math.max(0, Math.min(1, v));
        root.sink.audio.volume = Math.round(v * 100) / 100;
        if (v > 0 && root.sink.audio.muted) root.sink.audio.muted = false;
    }

    function setMic(v) {
        if (!root.sourceReady) return;
        v = Math.max(0, Math.min(1, v));
        root.source.audio.volume = Math.round(v * 100) / 100;
        if (v > 0 && root.source.audio.muted) root.source.audio.muted = false;
    }

    function setBrightness(v) {
        Brightness.setValue(v);
    }

    function toggleMute() {
        if (root.sinkReady) root.sink.audio.muted = !root.sink.audio.muted;
    }

    function toggleMicMute() {
        if (root.sourceReady) root.source.audio.muted = !root.source.audio.muted;
    }
}
