pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io
import qs.theme
import qs.services

// ============================================================
//  Ryu Shell · Ajustes (estado del panel)
//  Se abre con el logo de la barra, con el engranaje del
//  selector de fondos o con:
//    qs -p <carpeta> ipc call settings toggle
//  Los cambios quedan en un borrador (draft) que solo ve la
//  vista previa. "Aplicar" los guarda en settings.json.
// ============================================================

Singleton {
    id: root

    property bool shown: false
    property string screenName: ""
    property string section: "appearance"
    property bool asking: false          // pregunta al cerrar con cambios
    property bool helping: false         // ventana de ayuda

    // ---------- Borrador ----------
    property var draft: ({})
    readonly property bool dirty: Object.keys(root.draft).length > 0

    function pick(name, saved) {
        return root.draft[name] !== undefined ? root.draft[name] : saved;
    }
    function savedValue(name) {
        return ({
            "appearance.motif": Theme.motif,
            "appearance.surfaceStyle": Theme.surfaceStyle,
            "appearance.matugenScheme": Theme.matugenScheme,
            "appearance.barOpacity": Theme.barOpacitySetting,
            "appearance.barTintPercent": Theme.barTintPercent,
            "appearance.panelOpacity": Theme.panelOpacityPercent,
            "bar.design": Theme.barDesign,
            "bar.position": Theme.barPosition,
            "fonts.mode": Theme.font.textMode,
            "fonts.ui": Theme.font.ui,
            "fonts.scale": Math.round(Theme.font.textScale * 100),
            "fonts.bold": Theme.font.textBold,
            "fonts.italic": Theme.font.textItalic,
            "fonts.spacing": Theme.font.textSpacing
        })[name];
    }
    function stage(name, value) {
        const next = Object.assign({}, root.draft);
        if (value === root.savedValue(name)) delete next[name];
        else next[name] = value;
        root.draft = next;
    }

    readonly property string motif: root.pick("appearance.motif", Theme.motif)
    readonly property string surfaceStyle: root.pick("appearance.surfaceStyle", Theme.surfaceStyle)
    readonly property string matugenScheme: root.pick("appearance.matugenScheme", Theme.matugenScheme)
    readonly property int barTintPercent: root.pick("appearance.barTintPercent", Theme.barTintPercent)
    readonly property int panelOpacityPercent: root.pick("appearance.panelOpacity", Theme.panelOpacityPercent)
    readonly property string design: root.pick("bar.design", Theme.barDesign)
    readonly property string position: root.pick("bar.position", Theme.barPosition)

    readonly property string textMode: root.pick("fonts.mode", Theme.font.textMode)
    readonly property string textFamily: root.pick("fonts.ui", Theme.font.ui)
    readonly property int textScale: root.pick("fonts.scale", Math.round(Theme.font.textScale * 100))
    readonly property bool textBold: root.pick("fonts.bold", Theme.font.textBold)
    readonly property bool textItalic: root.pick("fonts.italic", Theme.font.textItalic)
    readonly property real textSpacing: root.pick("fonts.spacing", Theme.font.textSpacing)

    readonly property int barOpacitySetting: root.pick("appearance.barOpacity", Theme.barOpacitySetting)
    readonly property int barOpacityPercent: root.barOpacitySetting >= 0
        ? Math.min(100, root.barOpacitySetting)
        : (root.surfaceStyle === "modern" ? 95 : (root.surfaceStyle === "transparent" ? 0 : 72))
    readonly property color barColor: Theme.alpha(
        Qt.tint(Theme.background, Theme.alpha(Theme.primary, root.barTintPercent / 100)),
        root.barOpacityPercent / 100)

    function apply() {
        const changes = root.draft;
        if (!Theme.setMany(changes)) return false;
        root.draft = ({});
        if ("appearance.matugenScheme" in changes) Wallpapers.repaint();
        return true;
    }
    function discard() { root.draft = ({}); }

    // Valores de fábrica de la sección abierta (se confirman con Aplicar)
    function defaults() {
        const factory = {
            "appearance": {
                "appearance.motif": "ryu", "appearance.surfaceStyle": "glass",
                "appearance.matugenScheme": "vibrant", "appearance.barOpacity": -1,
                "appearance.barTintPercent": 30, "appearance.panelOpacity": 97
            },
            "bar": { "bar.design": "ryuketsu", "bar.position": "top" },
            "fonts": {
                "fonts.mode": "ryu", "fonts.ui": "Space Grotesk", "fonts.scale": 100,
                "fonts.bold": false, "fonts.italic": false, "fonts.spacing": 0
            }
        }[root.section];
        for (const name in factory) root.stage(name, factory[name]);
    }

    // ---------- Abrir y cerrar ----------
    function open(screen) {
        if (root.shown) return;
        root.screenName = screen;
        root.shown = true;
    }
    function close() {
        root.asking = false;
        root.helping = false;
        root.shown = false;
    }
    function requestClose() {
        if (root.dirty) root.asking = true;
        else root.close();
    }
    function toggle(screen) {
        if (root.shown) root.requestClose();
        else root.open(screen);
    }

    IpcHandler {
        target: "settings"
        function toggle(): void { root.toggle(""); }
    }
}
