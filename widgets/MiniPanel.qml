import QtQuick
import qs.theme

// Panel en miniatura (imitacion) para la vista previa de Textos.
// kind: calendar | volume | bluetooth | network
// Todos los textos usan PreviewText, es decir, el borrador del panel.
Rectangle {
    id: root

    property string kind: "calendar"

    width: 340
    height: body.height + 2 * Theme.spacing.lg
    radius: Theme.radius.xl
    color: Theme.panelBackground
    border.width: 1
    border.color: Theme.primary
    clip: true

    Item {
        id: body
        x: Theme.spacing.lg
        y: Theme.spacing.lg
        width: parent.width - 2 * Theme.spacing.lg
        height: Math.max(cal.height, vol.height, blue.height, net.height)

        Column {
            id: cal
            visible: root.kind === "calendar"
            width: parent.width
            spacing: Theme.spacing.xs
            PreviewText { text: "diciembre 2026"; size: Theme.font.lg; weight: Theme.font.bold; color: Theme.surfaceText }
            PreviewText { text: "L   M   X   J   V   S   D"; size: Theme.font.xs; color: Theme.surfaceVariantText }
            PreviewText { text: "Hoy · viernes 11 de diciembre"; size: Theme.font.md; color: Theme.primary }
            PreviewText { text: "Clase 7:00 a. m."; size: Theme.font.sm; color: Theme.surfaceText }
            PreviewText { text: "Reunión 3:00 p. m."; size: Theme.font.sm; color: Theme.surfaceText }
            PreviewText { text: "Cúcuta · 29 °C"; size: Theme.font.md; weight: Theme.font.medium; color: Theme.surfaceText }
            PreviewText { text: "Parcialmente nublado"; size: Theme.font.xs; color: Theme.surfaceVariantText }
        }

        Column {
            id: vol
            visible: root.kind === "volume"
            width: parent.width
            spacing: Theme.spacing.xs
            PreviewText { text: "Volumen"; size: Theme.font.lg; weight: Theme.font.bold; color: Theme.surfaceText }
            PreviewText { text: "Altavoces · 60 %"; size: Theme.font.md; color: Theme.primary }
            PreviewText { text: "Spotify · 80 %"; size: Theme.font.sm; color: Theme.surfaceText }
            PreviewText { text: "Opera · 40 %"; size: Theme.font.sm; color: Theme.surfaceText }
            PreviewText { text: "Desliza para ajustar cada aplicación"; size: Theme.font.xs; color: Theme.surfaceVariantText }
        }

        Column {
            id: blue
            visible: root.kind === "bluetooth"
            width: parent.width
            spacing: Theme.spacing.xs
            PreviewText { text: "Bluetooth"; size: Theme.font.lg; weight: Theme.font.bold; color: Theme.surfaceText }
            PreviewText { text: "Manba One · conectado"; size: Theme.font.md; color: Theme.primary }
            PreviewText { text: "ATTACK SHARK X3 · 72 %"; size: Theme.font.sm; color: Theme.surfaceText }
            PreviewText { text: "Buscar dispositivos"; size: Theme.font.sm; weight: Theme.font.medium; color: Theme.surfaceText }
            PreviewText { text: "Pon el dispositivo en modo de emparejar"; size: Theme.font.xs; color: Theme.surfaceVariantText }
        }

        Column {
            id: net
            visible: root.kind === "network"
            width: parent.width
            spacing: Theme.spacing.xs
            PreviewText { text: "Red"; size: Theme.font.lg; weight: Theme.font.bold; color: Theme.surfaceText }
            PreviewText { text: "Wi-Fi · Casa"; size: Theme.font.md; color: Theme.primary }
            PreviewText { text: "Señal excelente"; size: Theme.font.sm; color: Theme.surfaceText }
            PreviewText { text: "Velocidad 300 Mb/s"; size: Theme.font.sm; color: Theme.surfaceText }
            PreviewText { text: "Revisa el cable o el Wi-Fi si no hay internet"; size: Theme.font.xs; color: Theme.surfaceVariantText }
        }
    }
}
