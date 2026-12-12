import QtQuick
import qs.theme

// Vista previa en vivo de la seccion Textos (imitaciones, no ventanas reales).
Column {
    id: root
    spacing: Theme.spacing.md

    RyuText {
        text: "Vista previa · pasa el mouse por el reloj y los íconos de la barra"
        color: Theme.surfaceText
        size: Theme.font.lg
    }

    // ---- Muestra ----
    Rectangle {
        width: root.width
        height: sample.height + 2 * Theme.spacing.lg
        radius: Theme.radius.md
        color: Theme.surfaceContainerHigh
        border.width: 1
        border.color: Theme.alpha(Theme.primary, 0.3)
        clip: true

        Column {
            id: sample
            x: Theme.spacing.lg
            y: Theme.spacing.lg
            width: parent.width - 2 * Theme.spacing.lg
            spacing: Theme.spacing.xs

            PreviewText { text: "Aa Bb Cc 0123"; size: Theme.font.xl; weight: Theme.font.bold; color: Theme.primary }
            PreviewText { width: parent.width; wrapMode: Text.WordWrap; text: "El veloz murciélago hindú comía feliz cardillo y kiwi."; size: Theme.font.md; color: Theme.surfaceText }
            PreviewText { width: parent.width; wrapMode: Text.WordWrap; text: "Texto pequeño de apoyo, así se verá en avisos y menús."; size: Theme.font.sm; color: Theme.surfaceVariantText }
        }
    }

    // ---- Notificación ----
    Rectangle {
        width: root.width
        height: notif.height + 2 * Theme.spacing.md
        radius: Theme.radius.md
        color: Theme.surfaceContainerHigh
        border.width: 1
        border.color: Theme.alpha(Theme.primary, 0.3)
        clip: true

        Row {
            id: notif
            x: Theme.spacing.md
            y: Theme.spacing.md
            spacing: Theme.spacing.md

            Rectangle { width: 36; height: 36; radius: 18; color: Theme.alpha(Theme.primary, 0.3) }
            Column {
                spacing: 2
                PreviewText { text: "Nueva notificación"; size: Theme.font.md; weight: Theme.font.medium; color: Theme.surfaceText }
                PreviewText { text: "Así se verá el cuerpo del mensaje."; size: Theme.font.sm; color: Theme.surfaceVariantText }
                PreviewText { text: "hace 2 min"; size: Theme.font.xs; color: Theme.surfaceVariantText }
            }
        }
    }

    // ---- Calendario ----
    Rectangle {
        width: root.width
        height: cal.height + 2 * Theme.spacing.md
        radius: Theme.radius.md
        color: Theme.surfaceContainerHigh
        border.width: 1
        border.color: Theme.alpha(Theme.primary, 0.3)
        clip: true

        Column {
            id: cal
            x: Theme.spacing.md
            y: Theme.spacing.md
            spacing: Theme.spacing.xs

            PreviewText { text: "diciembre 2026"; size: Theme.font.lg; weight: Theme.font.bold; color: Theme.surfaceText }
            PreviewText { text: "L   M   X   J   V   S   D"; size: Theme.font.xs; color: Theme.surfaceVariantText }
            PreviewText { text: "Hoy · Reunión 3:00 p. m."; size: Theme.font.sm; color: Theme.primary }
        }
    }

    // ---- Barra ----
    Rectangle {
        width: root.width
        height: 40
        radius: Theme.radius.md
        color: Theme.surfaceContainerHigh
        border.width: 1
        border.color: Theme.alpha(Theme.primary, 0.3)
        clip: true

        Row {
            x: Theme.spacing.md
            anchors.verticalCenter: parent.verticalCenter
            spacing: Theme.spacing.lg

            PreviewText { text: "Escritorio 1"; size: Theme.font.sm; color: Theme.surfaceText }
            PreviewText { text: "Volumen 60 %"; size: Theme.font.sm; color: Theme.surfaceText }
            PreviewText { text: "Wi-Fi"; size: Theme.font.sm; color: Theme.surfaceText }
        }
    }

    // ---- App de KDE (siempre con la fuente de KDE) ----
    Rectangle {
        width: root.width
        height: dolphin.height + 2 * Theme.spacing.md
        radius: Theme.radius.md
        color: Theme.surfaceContainerHigh
        border.width: 1
        border.color: Theme.alpha(Theme.primary, 0.3)
        clip: true

        Column {
            id: dolphin
            x: Theme.spacing.md
            y: Theme.spacing.md
            spacing: Theme.spacing.xs

            Text { text: "Dolphin · Documentos"; font.family: Theme.kdeFamily; font.pixelSize: 13; color: Theme.surfaceText }
            Text { text: "Inicio   Documentos   Descargas   Imágenes"; font.family: Theme.kdeFamily; font.pixelSize: 12; color: Theme.surfaceVariantText }
            Text { text: "Las apps de KDE usan la fuente de KDE."; font.family: Theme.kdeFamily; font.pixelSize: 11; color: Theme.surfaceVariantText }
        }
    }
}
