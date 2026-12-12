import QtQuick
import qs.theme

// Texto unico de Ryu Shell.
// Aqui vive lo comun a todos los textos: la familia de la tipografia.
// Cada widget mantiene su propio tamano (font.pixelSize) y color.
// Reloj, NumStyle, iconos y titulos de motivo NO usan este componente.
Text {
    id: root

    font.family: Theme.font.ui
}
