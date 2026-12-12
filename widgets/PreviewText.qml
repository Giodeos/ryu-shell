import QtQuick
import qs.theme
import qs.services

// Texto de la vista previa de Textos: usa el borrador del panel
// (SettingsPanel.text*), no lo que ya esta aplicado en la shell.
Text {
    id: root

    property real size: Theme.font.md
    property int weight: Theme.font.regular

    readonly property string shownFamily:
        (SettingsPanel.textMode === "kde" && Theme.kdeFamily !== "") ? Theme.kdeFamily : SettingsPanel.textFamily

    font.family: root.shownFamily
    font.pixelSize: Math.round(root.size * SettingsPanel.textScale / 100)
    font.weight: SettingsPanel.textBold ? root.bump(root.weight) : root.weight
    font.italic: SettingsPanel.textItalic
    font.letterSpacing: SettingsPanel.textSpacing

    function bump(w) {
        if (w < 400) return 400;
        if (w < 500) return 500;
        if (w < 700) return 700;
        if (w < 800) return 800;
        return 900;
    }
}
