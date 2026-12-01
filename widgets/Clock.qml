import QtQuick
import QtQuick.Layouts
import Quickshell
import qs.theme

// ============================================================
//  Ryu Shell · Reloj de la barra
//  Horizontal (por defecto):  09:47 p.m. · Dom 22 Nov
//  Vertical (barra lateral):  09 / 47 / p.m. / — / Dom / 22
//  Apilado (diseño C):        09:47 p.m. arriba, Dom 22 Nov abajo
//  Calendario (4.7):
//    hovered → el mouse está sobre el reloj (abre el calendario)
//    pinned  → clic: el calendario queda fijo hasta otro clic
//    open    → el calendario está abierto (lo pone quien lo abre)
//  Con el mouse encima, el calendario abierto o fijo, la fecha
//  corta pasa a la larga con animación: "Martes, 01 de diciembre"
//  (horizontal y apilado; en vertical no cambia).
// ============================================================

Item {
    id: root

    property bool vertical: false
    property bool stacked: false
    property bool pinned: false
    property bool open: false
    readonly property bool hovered: area.containsMouse
    readonly property bool expanded: root.hovered || root.pinned || root.open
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
    readonly property string dayShort: daysShort[now.getDay()]
    readonly property string dateShort: dayShort + " " + now.getDate() + " " + monthsShort[now.getMonth()]
    readonly property string dateLong: daysLong[now.getDay()] + ", " + String(now.getDate()).padStart(2, "0")
                                       + " de " + monthsLong[now.getMonth()]

    readonly property color numberColor: Theme.clockText
    readonly property color accentColor: Theme.primary
    readonly property int numberSize: Theme.font.lg
    readonly property int suffixSize: Math.max(Theme.font.xs, Math.round(numberSize * suffixScale))

    readonly property string mode: vertical ? "vertical" : (stacked ? "stacked" : "row")
    readonly property int stackSize: Theme.font.md + 1
    readonly property int stackSuffixSize: Math.max(10, Math.round(stackSize * 0.6))

    implicitWidth: mode === "vertical" ? colLayout.implicitWidth
                 : mode === "stacked" ? stackLayout.implicitWidth : rowLayout.implicitWidth
    implicitHeight: mode === "vertical" ? colLayout.implicitHeight
                  : mode === "stacked" ? stackLayout.implicitHeight : rowLayout.implicitHeight

    scale: area.pressed ? 0.96 : 1.0
    Behavior on scale {
        NumberAnimation { duration: Theme.anim.fast; easing.type: Theme.anim.easing }
    }

    // ---------- Fecha que cambia de corta a larga ----------
    // El ancho se anima y los dos textos se funden entre sí.
    component SwapDate: Item {
        id: swap
        property int pixelSize: Theme.font.md
        property color textColor: Theme.surfaceText
        property bool centerText: false

        implicitWidth: root.expanded ? longText.implicitWidth : shortText.implicitWidth
        implicitHeight: shortText.implicitHeight
        baselineOffset: shortText.baselineOffset
        clip: true

        Behavior on implicitWidth {
            NumberAnimation { duration: Theme.anim.normal; easing.type: Theme.anim.easing }
        }

        Text {
            id: shortText
            x: swap.centerText ? Math.round((swap.width - width) / 2) : 0
            text: root.dateShort
            font.family: Theme.font.ui
            font.pixelSize: swap.pixelSize
            font.weight: Theme.font.medium
            color: swap.textColor
            opacity: root.expanded ? 0 : 1
            Behavior on opacity {
                NumberAnimation { duration: Theme.anim.normal; easing.type: Theme.anim.easing }
            }
        }

        Text {
            id: longText
            x: swap.centerText ? Math.round((swap.width - width) / 2) : 0
            text: root.dateLong
            font.family: Theme.font.ui
            font.pixelSize: swap.pixelSize
            font.weight: Theme.font.medium
            color: swap.textColor
            opacity: root.expanded ? 1 : 0
            Behavior on opacity {
                NumberAnimation { duration: Theme.anim.normal; easing.type: Theme.anim.easing }
            }
        }
    }

    // ---------- Horizontal ----------
    RowLayout {
        id: rowLayout
        visible: root.mode === "row"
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
            font.pixelSize: root.suffixSize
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
        SwapDate {
            pixelSize: Theme.font.md
            textColor: Theme.surfaceText
            Layout.alignment: Qt.AlignBaseline
        }
    }

    // ---------- Apilado (C · Compacta) ----------
    ColumnLayout {
        id: stackLayout
        visible: root.mode === "stacked"
        anchors.centerIn: parent
        spacing: 0

        RowLayout {
            spacing: 0
            Layout.alignment: Qt.AlignHCenter

            Text {
                text: root.hh
                font.family: Theme.font.clock
                font.pixelSize: root.stackSize
                font.weight: Theme.font.bold
                font.features: { "tnum": 1 }
                color: root.numberColor
                Layout.alignment: Qt.AlignBaseline
            }
            Text {
                text: ":"
                font.family: Theme.font.clock
                font.pixelSize: root.stackSize
                font.weight: Theme.font.bold
                color: root.accentColor
                Layout.alignment: Qt.AlignBaseline
            }
            Text {
                text: root.mm
                font.family: Theme.font.clock
                font.pixelSize: root.stackSize
                font.weight: Theme.font.bold
                font.features: { "tnum": 1 }
                color: root.numberColor
                Layout.alignment: Qt.AlignBaseline
            }
            Text {
                text: root.suffix
                font.family: Theme.font.clock
                font.pixelSize: root.stackSuffixSize
                font.weight: Theme.font.medium
                color: root.accentColor
                Layout.alignment: Qt.AlignBaseline
                Layout.leftMargin: 2
            }
        }
        SwapDate {
            pixelSize: Theme.font.xs
            textColor: Theme.surfaceVariantText
            centerText: true
            Layout.alignment: Qt.AlignHCenter
        }
    }

    // ---------- Vertical (sin fecha larga: no cabe) ----------
    ColumnLayout {
        id: colLayout
        visible: root.mode === "vertical"
        anchors.centerIn: parent
        spacing: 0

        Text {
            text: root.hh
            font.family: Theme.font.clock
            font.pixelSize: root.numberSize
            font.weight: Theme.font.medium
            font.features: { "tnum": 1 }
            color: root.numberColor
            Layout.alignment: Qt.AlignHCenter
        }
        Text {
            text: root.mm
            font.family: Theme.font.clock
            font.pixelSize: root.numberSize
            font.weight: Theme.font.medium
            font.features: { "tnum": 1 }
            color: root.numberColor
            Layout.alignment: Qt.AlignHCenter
        }
        Text {
            text: root.suffix
            font.family: Theme.font.clock
            font.pixelSize: root.suffixSize
            font.weight: Theme.font.medium
            color: root.accentColor
            Layout.alignment: Qt.AlignHCenter
            Layout.topMargin: 2
        }
        Rectangle {
            implicitWidth: 18
            implicitHeight: 1
            color: root.accentColor
            Layout.alignment: Qt.AlignHCenter
            Layout.topMargin: Theme.spacing.sm
            Layout.bottomMargin: Theme.spacing.sm
        }
        Text {
            text: root.dayShort
            font.family: Theme.font.ui
            font.pixelSize: Theme.font.sm
            font.weight: Theme.font.medium
            color: Theme.surfaceVariantText
            Layout.alignment: Qt.AlignHCenter
        }
        Text {
            text: root.now.getDate()
            font.family: Theme.font.clock
            font.pixelSize: Theme.font.md
            font.weight: Theme.font.medium
            color: Theme.surfaceText
            Layout.alignment: Qt.AlignHCenter
        }
    }

    // ---------- Mouse: hover abre, clic fija/suelta ----------
    MouseArea {
        id: area
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.pinned = !root.pinned
    }
}