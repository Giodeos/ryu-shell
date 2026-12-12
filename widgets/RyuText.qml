import QtQuick
import qs.theme

// Texto unico de Ryu Shell.
// Aqui vive lo comun a todos los textos: familia, tamano, grosor, cursiva
// y espaciado. Los ajustes de la seccion Textos (Theme.font.text*) se
// aplican aqui, encima de lo que fija cada widget.
//   size   = tamano base del widget (px); se multiplica por la escala.
//   weight = grosor base del widget; la negrita sube un nivel.
// Reloj, NumStyle, iconos y titulos de motivo NO usan este componente.
Text {
    id: root

    property real size: Theme.font.md
    property int weight: Theme.font.regular

    font.family: Theme.font.ui
    font.pixelSize: Math.round(root.size * Theme.font.textScale)
    font.weight: Theme.font.textBold ? root.bump(root.weight) : root.weight
    font.italic: Theme.font.textItalic
    font.letterSpacing: Theme.font.textSpacing

    // Negrita: sube un nivel de grosor (400 > 500 > 700 > 800 > 900)
    function bump(w) {
        if (w < 400) return 400;
        if (w < 500) return 500;
        if (w < 700) return 700;
        if (w < 800) return 800;
        return 900;
    }
}
