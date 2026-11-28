import QtQuick
import QtQuick.Layouts
import Quickshell
import qs.theme

// ============================================================
//  Ryu Shell · Reloj de la barra (estilo por defecto)
//  09:47 p.m. · Dom 22 Nov
//  Clic → fecha larga con año (vuelve sola a los 6 s)
// ============================================================

Item {
    id: root

    property bool showLong: false
    readonly property real suffixScale: 0.42

    readonly property var daysShort: ["Dom", "Lun", "Mar", "Mié", "Jue", "Vie", "Sáb"]
    readonly property var daysLong: ["Domingo", "Lunes", "Martes", "Miércoles", "Jueves", "Viernes", "Sábado"]
    readonly property var monthsShort: ["Ene", "Feb", "Mar", "Abr", "May", "Jun", "Jul", "Ago", "Sep", "Oct", "Nov", "Dic"]
    readonly property var monthsLong: ["enero", "febrero", "marzo", "abril", "mayo", "junio", "julio", "agosto", "septiembre", "octubre", "noviembre", "diciembre"]

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }

    readonly property date now: clock.date
    readonly property int h24: now.getHours()
    readonly property string hh: String((h24 % 12) === 0 ? 12 : h24 % 12).padStart(2, "0")
    readonly property string mm: String(now.getMinutes()).padStart(2, "0")
    readonly property string suffix: h24 < 12 ? "a.m." : "p.m."
    readonly property string dateShort: daysShort[now.getDay()] + " " + now.getDate() + " " + monthsShort[now.getMonth()]
    readonly property string dateLong: daysLong[now.getDay()] + ", " + now.getDate() + " de " + monthsLong[now.getMonth()] + " de " + now.getFullYear()

    readonly property color numberColor: Theme.clockText
    readonly property color accentColor: Theme.primary
    readonly property int numberSize: Theme.font.lg

    implicitWidth: row.implicitWidth
    implicitHeight: row.implicitHeight

    RowLayout {
        id: row
        anchors.centerIn: parent
        spacing: 0

        Text {
            text: root.hh
            font.family: Theme.font.clock
            font.pixelSize: root.numberSize
            font.weight: Theme.font.medium
            font.features: { "tnum": 1 }
            color: root.numberColor
            Layout.alignment: Qt.AlignBaseline
        }
        Text {
            text: ":"
            font.family: Theme.font.clock
            font.pixelSize: root.numberSize
            font.weight: Theme.font.medium
            color: root.accentColor
            Layout.alignment: Qt.AlignBaseline
        }
        Text {
            text: root.mm
            font.family: Theme.font.clock
            font.pixelSize: root.numberSize
            font.weight: Theme.font.medium
            font.features: { "tnum": 1 }
            color: root.numberColor
            Layout.alignment: Qt.AlignBaseline
        }
        Text {
            text: root.suffix
            font.family: Theme.font.clock
            font.pixelSize: Math.max(Theme.font.xs, Math.round(root.numberSize * root.suffixScale))
            font.weight: Theme.font.medium
            color: root.accentColor
            Layout.alignment: Qt.AlignBaseline
            Layout.leftMargin: 3
        }
        Text {
            text: "·"
            font.family: Theme.font.ui
            font.pixelSize: Theme.font.md
            font.weight: Theme.font.bold
            color: root.accentColor
            Layout.alignment: Qt.AlignBaseline
            Layout.leftMargin: Theme.spacing.sm
            Layout.rightMargin: Theme.spacing.sm
        }
        Text {
            text: root.showLong ? root.dateLong : root.dateShort
            font.family: Theme.font.ui
            font.pixelSize: Theme.font.md
            font.weight: Theme.font.medium
            color: Theme.surfaceText
            Layout.alignment: Qt.AlignBaseline
        }
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: {
            root.showLong = !root.showLong;
            if (root.showLong) backTimer.restart();
        }
    }

    Timer {
        id: backTimer
        interval: 6000
        onTriggered: root.showLong = false
    }
}