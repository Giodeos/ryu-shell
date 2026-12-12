import QtQuick
import qs.theme

// Texto unico de Ryu Shell.
// Aqui vive lo comun a todos los textos: familia, cursiva y espaciado
// (se leen de los ajustes, en Theme.font). Cada widget mantiene su propio
// tamano (font.pixelSize), grosor y color.
// Reloj, NumStyle, iconos y titulos de motivo NO usan este componente.
Text {
    id: root

    font.family: Theme.font.ui
    font.italic: Theme.font.textItalic
    font.letterSpacing: Theme.font.textSpacing
}
