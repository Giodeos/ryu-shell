import QtQuick
import qs.theme
import qs.services

// Ventana en miniatura de la vista previa de Textos.
// Lleva dentro un widget real; mide solo el widget y le pone el mismo
// margen (pad) que tendria en su ventana real. zoom = escala sobre el
// tamano real. Es ambito de texto: todo RyuText de adentro lee el borrador
// del panel. Bloquea el mouse para no tocar servicios reales.
Item {
    id: root

    default property alias content: inner.data
        property string title: ""
        property real zoom: 0.6
        property real pad: Theme.spacing.lg

        property real naturalWidth: inner.width + 2 * root.pad
        property real naturalHeight: inner.height + 2 * root.pad
        property real shownWidth: Math.round(root.naturalWidth * root.zoom)

        readonly property real k: root.naturalWidth > 0 ? root.shownWidth / root.naturalWidth : 1
        readonly property real headerH: 22

        // ---- Ambito de texto (lo lee RyuText) ----
        readonly property bool textScope: true
        readonly property string scopeFamily:
        (SettingsPanel.textMode === "kde" && Theme.kdeFamily !== "") ? Theme.kdeFamily : SettingsPanel.textFamily
        readonly property real scopeScale: SettingsPanel.textScale / 100
        readonly property bool scopeBold: SettingsPanel.textBold
        readonly property bool scopeItalic: SettingsPanel.textItalic
        readonly property real scopeSpacing: SettingsPanel.textSpacing

        width: root.shownWidth
        height: root.headerH + Math.round(root.naturalHeight * root.k)

        Rectangle {
            anchors.fill: parent
            radius: Theme.radius.md
            color: Theme.surfaceContainerHigh
            border.width: 1
            border.color: Theme.alpha(Theme.primary, 0.3)
        }

        Text {
            x: Theme.spacing.sm
            height: root.headerH
            verticalAlignment: Text.AlignVCenter
            text: root.title
            font.family: Theme.font.ui
            font.pixelSize: 11
            color: Theme.surfaceVariantText
        }

        Item {
            id: view
            y: root.headerH
            width: parent.width
            height: parent.height - root.headerH
            clip: true

            Item {
                id: holder
                width: root.naturalWidth
                height: root.naturalHeight
                scale: root.k
                transformOrigin: Item.TopLeft

                Item {
                    id: inner
                    x: root.pad
                    y: root.pad
                    width: childrenRect.width
                    height: childrenRect.height
                }
            }
        }

        // Bloquea clics y rueda sobre el widget en miniatura
        MouseArea {
            anchors.fill: parent
            acceptedButtons: Qt.AllButtons
            hoverEnabled: true
            onWheel: wheel => wheel.accepted = true
        }
}
