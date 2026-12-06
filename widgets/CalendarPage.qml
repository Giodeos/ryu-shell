import QtQuick
import Quickshell
import qs.theme
import qs.services

// ============================================================
//  Ryu Shell · Contenido del calendario
//  Dos columnas:
//  · Izquierda: calendario
//    - Encabezado "Martes, 01 de diciembre": solo con la barra
//      vertical (en horizontal la fecha larga va en el reloj)
//    - Título "Diciembre 2026 ▾": clic → meses → años
//    - Flechas y rueda: mes, año o bloque de 12 años
//    - Botón Hoy y botón de Google Calendar (ventana app)
//    - Semana desde el lunes y número de semana (ISO)
//    - Hoy resaltado; festivos y domingos en color de error
//    - Fases lunares (aproximadas, pueden correrse un día)
//    - Google Calendar: punto en los días con eventos; clic en
//      un día → su agenda a la derecha
//  · Derecha: agenda del día elegido y próximos 3 festivos
//    (queda espacio libre debajo para el clima, tarea 4.7c)
//    - Si no hay dirección iCal guardada (o al pulsar el
//      engranaje de abajo) la agenda se cambia por un campo
//      para pegarla y guardarla (GoogleCalendar.saveUrl)
//  zoom: tamaño de todo el panel (1.0 = original, 1.15 = +15 %)
//  open: al pasar a true vuelve siempre al mes actual.
//  wantsKeyboard: true cuando se muestra el campo de texto
//  (quien aloja el panel debe pedirle el teclado a la capa).
// ============================================================

Item {
    id: root

    property bool open: false
    onOpenChanged: {
        if (root.open) {
            root.goToday();
            GoogleCalendar.refreshIfStale();
        } else {
            root.editing = false;
            urlField.text = "";
        }
    }

    // ---------- Configuración de la dirección iCal ----------
    property bool editing: false
    readonly property bool showSetup: !GoogleCalendar.configured || root.editing
    readonly property bool wantsKeyboard: root.showSetup
    onEditingChanged: if (root.editing) Qt.callLater(() => urlField.forceActiveFocus())

    function submitUrl() {
        if (GoogleCalendar.saveUrl(urlField.text)) {
            urlField.text = "";
            root.editing = false;
        }
    }

    // ---------- Tamaño general ----------
    readonly property real zoom: 1.15

    // ---------- Medidas (sin zoom) ----------
    readonly property int cell: 40
    readonly property int cellGap: 2
    readonly property int columns: 8          // Sem + 7 días
    readonly property int headRow: 26
    readonly property int contentWidth: root.columns * root.cell + (root.columns - 1) * root.cellGap
    readonly property int viewsHeight: root.headRow + 6 * root.cell + 6 * root.cellGap
    readonly property int sideWidth: 270      // columna derecha
    readonly property int colGap: 16          // espacio a cada lado del separador
    readonly property int agendaRows: 4       // filas fijas de la agenda (el panel no salta)

    // Tamaños de letra del calendario (más grandes que la barra)
    readonly property int titleSize: Theme.font.lg       // 20 · encabezado
    readonly property int monthSize: Theme.font.md + 2   // 17 · mes y año
    readonly property int daySize: Theme.font.md         // 15 · días
    readonly property int headSize: Theme.font.sm        // 13 · L M M J V S D
    readonly property int weekSize: Theme.font.xs + 1    // 12 · número de semana
    readonly property int listSize: Theme.font.md        // 15 · próximos festivos
    readonly property int smallSize: Theme.font.sm       // 13 · "en 7 días"
    readonly property int moonSize: 11                   // ícono de luna

    // Tamaño del contenido sin zoom y tamaño final del panel
    readonly property real baseWidth: root.contentWidth + root.colGap * 2 + 1 + root.sideWidth
    readonly property real baseHeight: Math.max(col.implicitHeight, side.implicitHeight)

    implicitWidth: root.baseWidth * root.zoom
    implicitHeight: root.baseHeight * root.zoom
    width: implicitWidth
    height: implicitHeight

    // ---------- Textos ----------
    readonly property var daysLong: ["Domingo", "Lunes", "Martes", "Miércoles", "Jueves", "Viernes", "Sábado"]
    readonly property var monthsLong: ["enero", "febrero", "marzo", "abril", "mayo", "junio", "julio", "agosto", "septiembre", "octubre", "noviembre", "diciembre"]
    readonly property var monthsTitle: ["Enero", "Febrero", "Marzo", "Abril", "Mayo", "Junio", "Julio", "Agosto", "Septiembre", "Octubre", "Noviembre", "Diciembre"]
    readonly property var monthsShort: ["Ene", "Feb", "Mar", "Abr", "May", "Jun", "Jul", "Ago", "Sep", "Oct", "Nov", "Dic"]
    readonly property var headers: ["Sem", "L", "M", "M", "J", "V", "S", "D"]

    // ---------- Hoy (cambia solo al cambiar de día) ----------
    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }

    readonly property int todayKey: Festivos.keyOf(clock.date)
    readonly property var today: new Date(Math.floor(root.todayKey / 10000),
                                          Math.floor(root.todayKey / 100) % 100 - 1,
                                          root.todayKey % 100)
    readonly property int todayYear: root.today.getFullYear()
    readonly property int todayMonth: root.today.getMonth()
    readonly property string todayHoliday: Festivos.nameOf(root.today)
    readonly property string dateTitle: root.daysLong[root.today.getDay()] + ", "
                                        + String(root.today.getDate()).padStart(2, "0")
                                        + " de " + root.monthsLong[root.todayMonth]

    // ---------- Vista: días · meses · años ----------
    property string mode: "days"
    property int viewYear: root.todayYear
    property int viewMonth: root.todayMonth
    readonly property bool onCurrentMonth: root.mode === "days"
                                           && root.viewYear === root.todayYear
                                           && root.viewMonth === root.todayMonth
    readonly property int yearsStart: Math.floor(root.viewYear / 12) * 12

    readonly property string navTitle: root.mode === "days" ? root.monthsTitle[root.viewMonth] + " " + root.viewYear
                                     : root.mode === "months" ? String(root.viewYear)
                                     : root.yearsStart + " – " + (root.yearsStart + 11)

    // ---------- Día elegido para la agenda (null = hoy) ----------
    property var selDate: null
    readonly property var agendaDate: root.selDate !== null ? root.selDate : root.today
    readonly property int agendaKey: Festivos.keyOf(root.agendaDate)
    readonly property string agendaTitle: root.agendaKey === root.todayKey
        ? "Hoy"
        : root.daysLong[root.agendaDate.getDay()] + " " + root.agendaDate.getDate()
          + " de " + root.monthsLong[root.agendaDate.getMonth()]
    readonly property string sideTitle: !root.showSetup ? "Agenda · " + root.agendaTitle
                                      : GoogleCalendar.configured ? "Cambiar dirección iCal"
                                      : "Conectar Google Calendar"
    readonly property var agendaEvents: GoogleCalendar.eventsOn(root.agendaDate)
    readonly property var agendaModel: {
        const ev = root.agendaEvents;
        if (ev.length <= root.agendaRows) return ev;
        return ev.slice(0, root.agendaRows - 1)
                 .concat([{ more: true, count: ev.length - (root.agendaRows - 1) }]);
    }

    function selectDay(d) {
        root.selDate = d;
        if (d.getMonth() !== root.viewMonth || d.getFullYear() !== root.viewYear) {
            root.viewYear = d.getFullYear();
            root.viewMonth = d.getMonth();
        }
    }

    function goToday() {
        root.viewYear = root.todayYear;
        root.viewMonth = root.todayMonth;
        root.mode = "days";
        root.selDate = null;
    }

    function shiftMonth(n) {
        const d = new Date(root.viewYear, root.viewMonth + n, 1);
        root.viewYear = d.getFullYear();
        root.viewMonth = d.getMonth();
    }

    // Flechas y rueda: según la vista
    function step(n) {
        if (root.mode === "days") root.shiftMonth(n);
        else if (root.mode === "months") root.viewYear += n;
        else root.viewYear += 12 * n;
    }

    // Clic en el título: días → meses → años → días
    function zoomOut() {
        root.mode = root.mode === "days" ? "months"
                  : root.mode === "months" ? "years"
                  : "days";
    }

    // ---------- Fases lunares (fases medias, aproximadas) ----------
    // 0 si ese día no hay fase principal; si hay, el glifo de la luna.
    function moonGlyph(d) {
        const syn = 29.530588861;          // mes lunar (días)
        const ref = 2451550.09765;         // luna nueva de referencia (6 ene 2000)
        const start = new Date(d.getFullYear(), d.getMonth(), d.getDate()).getTime() / 86400000 + 2440587.5;
        const n0 = (start - ref) / syn;
        const n1 = (start + 1 - ref) / syn;
        const phases = [[0, 0xF0F64], [0.25, 0xF0F61], [0.5, 0xF0F62], [0.75, 0xF0F63]];
        for (let i = 0; i < phases.length; i++) {
            const k = phases[i][0];
            if (Math.floor(n1 - k) > Math.floor(n0 - k)) return phases[i][1];
        }
        return 0;
    }

    // 6 semanas fijas (el panel no cambia de alto entre meses)
    readonly property var cells: {
        const first = new Date(root.viewYear, root.viewMonth, 1);
        const offset = (first.getDay() + 6) % 7;       // lunes = 0
        const out = [];
        for (let r = 0; r < 6; r++) {
            const monday = new Date(root.viewYear, root.viewMonth, 1 - offset + r * 7);
            out.push({ week: true, label: String(Festivos.weekNumber(monday)),
                       inMonth: true, today: false, holiday: "", sunday: false, moon: 0,
                       date: null, key: 0, events: 0 });
            for (let c = 0; c < 7; c++) {
                const d = new Date(monday.getFullYear(), monday.getMonth(), monday.getDate() + c);
                out.push({ week: false, label: String(d.getDate()),
                           inMonth: d.getMonth() === root.viewMonth,
                           today: Festivos.keyOf(d) === root.todayKey,
                           holiday: Festivos.nameOf(d),
                           sunday: c === 6,
                           moon: root.moonGlyph(d),
                           date: d,
                           key: Festivos.keyOf(d),
                           events: GoogleCalendar.eventsOn(d).length });
            }
        }
        return out;
    }

    // ---------- Próximos festivos ----------
    readonly property var nextHolidays: Festivos.upcoming(root.today, 3)

    function whenText(date) {
        const n = Festivos.daysBetween(root.today, date);
        if (n === 0) return "Hoy";
        if (n === 1) return "Mañana";
        return "en " + n + " días";
    }

    // ---------- Rueda del mouse (solo sobre el calendario) ----------
    MouseArea {
        anchors.left: parent.left
        anchors.top: parent.top
        width: root.contentWidth * root.zoom
        height: parent.height
        acceptedButtons: Qt.NoButton
        onWheel: wheel => {
            if (wheel.angleDelta.y > 0) root.step(-1);
            else if (wheel.angleDelta.y < 0) root.step(1);
        }
    }

    // ---------- Botón de flecha ----------
    component NavButton: Item {
        id: btn
        property int glyph: 0
        signal clicked()

        width: 34
        height: 34

        Rectangle {
            anchors.fill: parent
            radius: Theme.radius.full
            color: btnArea.containsMouse ? Theme.alpha(Theme.primary, Theme.state.focus) : "transparent"
            Behavior on color {
                ColorAnimation { duration: Theme.anim.fast; easing.type: Theme.anim.easing }
            }
        }

        Text {
            anchors.centerIn: parent
            text: String.fromCodePoint(btn.glyph)
            font.family: Theme.font.icons
            font.pixelSize: 24
            color: Theme.primary
            scale: btnArea.pressed ? 0.88 : 1.0
        }

        MouseArea {
            id: btnArea
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: btn.clicked()
        }
    }

    // ---------- Casilla de mes o año ----------
    component PickCell: Item {
        id: pick
        property string label: ""
        property bool current: false     // mes/año de hoy
        property bool selected: false    // el que se está viendo
        signal picked()

        width: Math.floor((root.contentWidth - 2 * Theme.spacing.sm) / 3)
        height: Math.floor((root.viewsHeight - 3 * Theme.spacing.sm) / 4)

        Rectangle {
            anchors.fill: parent
            radius: Theme.radius.lg
            color: pick.current ? Theme.primary
                 : pickArea.containsMouse ? Theme.alpha(Theme.primary, Theme.state.focus)
                 : pick.selected ? Theme.alpha(Theme.primary, Theme.state.hover)
                 : "transparent"
            border.width: pick.selected && !pick.current ? 1 : 0
            border.color: Theme.alpha(Theme.primary, 0.6)
            Behavior on color {
                ColorAnimation { duration: Theme.anim.fast; easing.type: Theme.anim.easing }
            }
        }

        Text {
            anchors.centerIn: parent
            text: pick.label
            font.family: Theme.font.ui
            font.pixelSize: root.daySize
            font.weight: pick.current ? Theme.font.bold : Theme.font.medium
            color: pick.current ? Theme.primaryText : Theme.surfaceText
        }

        MouseArea {
            id: pickArea
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: pick.picked()
        }
    }

    // ============================================================
    //  Todo el contenido va dentro de "scaler": se dibuja a
    //  tamaño normal y se agranda con root.zoom.
    // ============================================================
    Item {
        id: scaler
        width: root.baseWidth
        height: root.baseHeight
        scale: root.zoom
        transformOrigin: Item.TopLeft

        // ========================================================
        //  Columna izquierda: calendario
        // ========================================================
        Column {
            id: col
            width: root.contentWidth
            spacing: Theme.spacing.md

            // ---------- Encabezado (solo barra vertical) ----------
            Column {
                visible: Theme.barVertical
                width: parent.width
                spacing: 2

                Text {
                    width: parent.width
                    horizontalAlignment: Text.AlignHCenter
                    elide: Text.ElideRight
                    text: root.dateTitle
                    font.family: Theme.font.ui
                    font.pixelSize: root.titleSize
                    font.weight: Theme.font.regular
                    color: Theme.surfaceText
                }
            }

            // Festivo de hoy (siempre visible si hoy es festivo)
            Text {
                visible: root.todayHoliday !== ""
                width: parent.width
                horizontalAlignment: Text.AlignHCenter
                elide: Text.ElideRight
                text: "Hoy es festivo · " + root.todayHoliday
                font.family: Theme.font.ui
                font.pixelSize: root.smallSize
                font.weight: Theme.font.medium
                color: Theme.error
            }

            // ---------- Navegación ----------
            Item {
                width: parent.width
                height: 34

                // Título: clic → meses → años
                Item {
                    id: titleBtn
                    anchors.left: parent.left
                    anchors.verticalCenter: parent.verticalCenter
                    width: titleRow.width + Theme.spacing.md * 2
                    height: 34

                    Rectangle {
                        anchors.fill: parent
                        radius: Theme.radius.full
                        color: titleArea.containsMouse ? Theme.alpha(Theme.primary, Theme.state.focus) : "transparent"
                        Behavior on color {
                            ColorAnimation { duration: Theme.anim.fast; easing.type: Theme.anim.easing }
                        }
                    }

                    Row {
                        id: titleRow
                        anchors.centerIn: parent
                        spacing: Theme.spacing.xs

                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            text: root.navTitle
                            font.family: Theme.font.ui
                            font.pixelSize: root.monthSize
                            font.weight: Theme.font.bold
                            color: Theme.primary
                        }
                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            text: String.fromCodePoint(0xF0140)
                            font.family: Theme.font.icons
                            font.pixelSize: 20
                            color: Theme.primary
                            rotation: root.mode === "days" ? 0 : 180
                            Behavior on rotation {
                                NumberAnimation { duration: Theme.anim.normal; easing.type: Theme.anim.easing }
                            }
                        }
                    }

                    MouseArea {
                        id: titleArea
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.zoomOut()
                    }
                }

                // Hoy · ‹ · › · Google Calendar
                Row {
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 2

                    Item {
                        id: todayBtn
                        anchors.verticalCenter: parent.verticalCenter
                        width: todayText.implicitWidth + Theme.spacing.md * 2
                        height: 28
                        opacity: root.onCurrentMonth && root.selDate === null ? 0 : 1
                        visible: opacity > 0
                        Behavior on opacity {
                            NumberAnimation { duration: Theme.anim.fast; easing.type: Theme.anim.easing }
                        }

                        Rectangle {
                            anchors.fill: parent
                            radius: Theme.radius.full
                            color: todayArea.containsMouse ? Theme.alpha(Theme.primary, Theme.state.focus * 1.5)
                                                           : Theme.alpha(Theme.primary, Theme.state.hover)
                            border.width: 1
                            border.color: Theme.alpha(Theme.primary, 0.6)
                        }

                        Text {
                            id: todayText
                            anchors.centerIn: parent
                            text: "Hoy"
                            font.family: Theme.font.ui
                            font.pixelSize: root.smallSize
                            font.weight: Theme.font.bold
                            color: Theme.primary
                        }

                        MouseArea {
                            id: todayArea
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: root.goToday()
                        }
                    }

                    NavButton {
                        glyph: 0xF0141
                        onClicked: root.step(-1)
                    }

                    NavButton {
                        glyph: 0xF0142
                        onClicked: root.step(1)
                    }

                    NavButton {
                        glyph: 0xF00ED
                        onClicked: Quickshell.execDetached(["chromium", "--app=https://calendar.google.com/calendar/u/0/r"])
                    }
                }
            }

            // ---------- Vistas (mismo tamaño: el panel no salta) ----------
            Item {
                width: root.contentWidth
                height: root.viewsHeight

                // ----- Días -----
                Grid {
                    columns: root.columns
                    spacing: root.cellGap
                    opacity: root.mode === "days" ? 1 : 0
                    visible: opacity > 0
                    Behavior on opacity {
                        NumberAnimation { duration: Theme.anim.fast; easing.type: Theme.anim.easing }
                    }

                    // Encabezados: Sem L M M J V S D
                    Repeater {
                        model: root.headers

                        Text {
                            required property var modelData
                            required property int index

                            width: root.cell
                            height: root.headRow
                            horizontalAlignment: Text.AlignHCenter
                            verticalAlignment: Text.AlignVCenter
                            text: modelData
                            font.family: Theme.font.ui
                            font.pixelSize: index === 0 ? root.weekSize : root.headSize
                            font.weight: Theme.font.bold
                            color: index === 0 ? Theme.alpha(Theme.outline, 0.8)
                                 : index === 7 ? Theme.error
                                 : Theme.surfaceVariantText
                        }
                    }

                    // Semanas y días
                    Repeater {
                        model: root.cells

                        Item {
                            id: dayCell
                            required property var modelData

                            readonly property bool isWeek: modelData.week
                            readonly property bool isToday: modelData.today
                            readonly property bool isHoliday: modelData.holiday !== ""
                            readonly property bool inMonth: modelData.inMonth
                            readonly property bool hasMoon: !isWeek && inMonth && modelData.moon !== 0
                            readonly property bool hasEvents: !isWeek && modelData.events > 0
                            readonly property bool isSel: !isWeek && modelData.key === root.agendaKey

                            width: root.cell
                            height: root.cell

                            Rectangle {
                                anchors.centerIn: parent
                                width: root.cell - 4
                                height: root.cell - 4
                                radius: 10
                                color: dayCell.isWeek ? "transparent"
                                     : dayCell.isToday ? Theme.primary
                                     : (dayCell.isHoliday && dayCell.inMonth) ? Theme.alpha(Theme.error, 0.16)
                                     : dayArea.containsMouse ? Theme.alpha(Theme.primary, Theme.state.focus)
                                     : "transparent"
                                border.width: dayCell.isSel && !dayCell.isToday ? 1.5 : 0
                                border.color: Theme.primary
                            }

                            // Número (sube un poco si hay luna debajo)
                            Text {
                                anchors.horizontalCenter: parent.horizontalCenter
                                anchors.verticalCenter: parent.verticalCenter
                                anchors.verticalCenterOffset: dayCell.hasMoon ? -5 : 0
                                text: dayCell.modelData.label
                                font.family: dayCell.isWeek ? Theme.font.ui : Theme.font.clock
                                font.pixelSize: dayCell.isWeek ? root.weekSize : root.daySize
                                font.weight: dayCell.isToday ? Theme.font.bold : Theme.font.medium
                                font.features: { "tnum": 1 }
                                color: dayCell.isWeek ? Theme.alpha(Theme.outline, 0.8)
                                     : dayCell.isToday ? Theme.primaryText
                                     : (dayCell.isHoliday || dayCell.modelData.sunday) ? Theme.error
                                     : Theme.surfaceText
                                opacity: dayCell.isWeek || dayCell.inMonth ? 1 : 0.35
                            }

                            // Fase lunar: debajo del número, centrada
                            Text {
                                visible: dayCell.hasMoon
                                width: root.cell
                                anchors.horizontalCenter: parent.horizontalCenter
                                anchors.verticalCenter: parent.verticalCenter
                                anchors.verticalCenterOffset: 10
                                horizontalAlignment: Text.AlignHCenter
                                text: dayCell.hasMoon ? String.fromCodePoint(dayCell.modelData.moon) : ""
                                font.family: Theme.font.icons
                                font.pixelSize: root.moonSize
                                color: dayCell.isToday ? Theme.primaryText : Theme.surfaceVariantText
                            }

                            // Punto de Google Calendar: arriba a la derecha
                            Rectangle {
                                visible: dayCell.hasEvents
                                width: 5
                                height: 5
                                radius: 3
                                anchors.right: parent.right
                                anchors.rightMargin: 10
                                anchors.top: parent.top
                                anchors.topMargin: 7
                                color: dayCell.isToday ? Theme.primaryText : Theme.primary
                                opacity: dayCell.inMonth ? 1 : 0.35
                            }

                            // Clic: elige el día para la agenda
                            MouseArea {
                                id: dayArea
                                anchors.fill: parent
                                enabled: !dayCell.isWeek
                                hoverEnabled: true
                                cursorShape: dayCell.isWeek ? Qt.ArrowCursor : Qt.PointingHandCursor
                                onClicked: root.selectDay(dayCell.modelData.date)
                            }
                        }
                    }
                }

                // ----- Meses -----
                Grid {
                    columns: 3
                    spacing: Theme.spacing.sm
                    opacity: root.mode === "months" ? 1 : 0
                    visible: opacity > 0
                    Behavior on opacity {
                        NumberAnimation { duration: Theme.anim.fast; easing.type: Theme.anim.easing }
                    }

                    Repeater {
                        model: 12

                        PickCell {
                            required property int index
                            label: root.monthsTitle[index]
                            current: root.viewYear === root.todayYear && index === root.todayMonth
                            selected: index === root.viewMonth
                            onPicked: {
                                root.viewMonth = index;
                                root.mode = "days";
                            }
                        }
                    }
                }

                // ----- Años -----
                Grid {
                    columns: 3
                    spacing: Theme.spacing.sm
                    opacity: root.mode === "years" ? 1 : 0
                    visible: opacity > 0
                    Behavior on opacity {
                        NumberAnimation { duration: Theme.anim.fast; easing.type: Theme.anim.easing }
                    }

                    Repeater {
                        model: 12

                        PickCell {
                            required property int index
                            readonly property int year: root.yearsStart + index
                            label: String(year)
                            current: year === root.todayYear
                            selected: year === root.viewYear
                            onPicked: {
                                root.viewYear = year;
                                root.mode = "months";
                            }
                        }
                    }
                }
            }
        }

        // ---------- Separador vertical entre columnas ----------
        Rectangle {
            x: root.contentWidth + root.colGap
            y: 0
            width: 1
            height: root.baseHeight
            color: Theme.alpha(Theme.primary, 0.35)
        }

        // ---------- Pie: última actualización + engranaje ----------
        Item {
            x: root.contentWidth + root.colGap * 2 + 1
            y: root.baseHeight - height
            width: root.sideWidth
            height: 22

            Text {
                anchors.left: parent.left
                anchors.verticalCenter: parent.verticalCenter
                width: parent.width - 28
                elide: Text.ElideRight
                visible: GoogleCalendar.configured
                text: GoogleCalendar.loaded
                      ? "Google Calendar · actualizado " + GoogleCalendar.fmtTime(new Date(GoogleCalendar.lastFetch))
                        + (GoogleCalendar.error !== "" ? " · sin actualizar" : "")
                      : (GoogleCalendar.error !== "" ? GoogleCalendar.error : "Google Calendar · cargando…")
                font.family: Theme.font.ui
                font.pixelSize: root.smallSize - 1
                color: GoogleCalendar.error !== "" ? Theme.error : Theme.surfaceVariantText
            }

            // Engranaje: cambiar la dirección iCal
            Item {
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                width: 22
                height: 22
                visible: GoogleCalendar.configured

                Rectangle {
                    anchors.fill: parent
                    radius: Theme.radius.full
                    color: gearArea.containsMouse || root.editing
                           ? Theme.alpha(Theme.primary, Theme.state.focus) : "transparent"
                }

                Text {
                    anchors.centerIn: parent
                    text: String.fromCodePoint(0xF0493)
                    font.family: Theme.font.icons
                    font.pixelSize: 16
                    color: Theme.primary
                }

                MouseArea {
                    id: gearArea
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.editing = !root.editing
                }
            }
        }

        // ========================================================
        //  Columna derecha: agenda y próximos festivos
        //  (debajo queda espacio libre para el clima, tarea 4.7c)
        // ========================================================
        Column {
            id: side
            x: root.contentWidth + root.colGap * 2 + 1
            y: 0
            width: root.sideWidth
            spacing: Theme.spacing.md

            // ---------- Título: agenda o configuración ----------
            Text {
                width: parent.width
                elide: Text.ElideRight
                text: root.sideTitle
                font.family: Theme.font.ui
                font.pixelSize: root.smallSize + 1
                font.weight: Theme.font.bold
                color: Theme.surfaceVariantText
            }

            // Alto fijo: el panel no salta al cambiar de día
            Item {
                width: parent.width
                height: root.agendaRows * 26

                // ----- Agenda (Google Calendar) -----
                Item {
                    anchors.fill: parent
                    visible: !root.showSetup

                    Text {
                        visible: root.agendaModel.length === 0
                        width: parent.width
                        height: 26
                        verticalAlignment: Text.AlignVCenter
                        elide: Text.ElideRight
                        text: !GoogleCalendar.loaded
                              ? (GoogleCalendar.error !== "" ? GoogleCalendar.error : "Cargando…")
                              : "Sin eventos"
                        font.family: Theme.font.ui
                        font.pixelSize: root.listSize
                        color: Theme.surfaceVariantText
                    }

                    Column {
                        width: parent.width

                        Repeater {
                            model: root.agendaModel

                            Item {
                                id: aRow
                                required property var modelData

                                width: parent.width
                                height: 26

                                Text {
                                    id: aTime
                                    visible: !aRow.modelData.more
                                    anchors.left: parent.left
                                    anchors.verticalCenter: parent.verticalCenter
                                    width: 86
                                    text: aRow.modelData.more ? ""
                                          : aRow.modelData.allDay ? "Todo el día"
                                          : aRow.modelData.timeText.split(" – ")[0]
                                    font.family: Theme.font.clock
                                    font.pixelSize: root.smallSize
                                    font.weight: Theme.font.medium
                                    font.features: { "tnum": 1 }
                                    color: Theme.primary
                                }

                                Text {
                                    visible: !aRow.modelData.more
                                    anchors.left: aTime.right
                                    anchors.right: parent.right
                                    anchors.verticalCenter: parent.verticalCenter
                                    elide: Text.ElideRight
                                    text: aRow.modelData.more ? "" : aRow.modelData.title
                                    font.family: Theme.font.ui
                                    font.pixelSize: root.listSize
                                    color: Theme.surfaceText
                                }

                                Text {
                                    visible: aRow.modelData.more === true
                                    anchors.left: parent.left
                                    anchors.verticalCenter: parent.verticalCenter
                                    text: aRow.modelData.more ? "+ " + aRow.modelData.count + " más" : ""
                                    font.family: Theme.font.ui
                                    font.pixelSize: root.smallSize
                                    color: Theme.surfaceVariantText
                                }
                            }
                        }
                    }
                }

                // ----- Campo para pegar la dirección iCal -----
                Item {
                    anchors.fill: parent
                    visible: root.showSetup

                    Text {
                        x: 0
                        y: 0
                        width: parent.width
                        height: 46
                        wrapMode: Text.WordWrap
                        maximumLineCount: 3
                        elide: Text.ElideRight
                        text: "Pega la «Dirección secreta en formato iCal» (Integrar el calendario)."
                        font.family: Theme.font.ui
                        font.pixelSize: root.smallSize - 1
                        color: Theme.surfaceVariantText
                    }

                    Rectangle {
                        id: urlBox
                        x: 0
                        y: 50
                        width: parent.width - 84
                        height: 32
                        radius: 8
                        color: Theme.alpha(Theme.primary, Theme.state.hover)
                        border.width: urlField.activeFocus ? 1.5 : 1
                        border.color: urlField.activeFocus ? Theme.primary : Theme.alpha(Theme.primary, 0.4)

                        TextInput {
                            id: urlField
                            anchors.fill: parent
                            anchors.leftMargin: 10
                            anchors.rightMargin: 10
                            verticalAlignment: TextInput.AlignVCenter
                            clip: true
                            selectByMouse: true
                            font.family: Theme.font.ui
                            font.pixelSize: root.smallSize
                            color: Theme.surfaceText
                            selectionColor: Theme.primary
                            selectedTextColor: Theme.primaryText
                            onAccepted: root.submitUrl()
                            Keys.onEscapePressed: {
                                urlField.text = "";
                                root.editing = false;
                            }
                        }

                        Text {
                            visible: urlField.text === ""
                            anchors.left: parent.left
                            anchors.leftMargin: 10
                            anchors.verticalCenter: parent.verticalCenter
                            text: "Pega la dirección aquí…"
                            width: parent.width - 20
                            elide: Text.ElideRight
                            font.family: Theme.font.ui
                            font.pixelSize: root.smallSize
                            color: Theme.surfaceVariantText
                            opacity: 0.7
                        }
                    }

                    Rectangle {
                        x: urlBox.width + 6
                        y: 50
                        width: parent.width - urlBox.width - 6
                        height: 32
                        radius: 8
                        color: saveArea.containsMouse && !GoogleCalendar.saving
                               ? Qt.lighter(Theme.primary, 1.15) : Theme.primary
                        opacity: GoogleCalendar.saving ? 0.6 : 1

                        Text {
                            anchors.centerIn: parent
                            text: GoogleCalendar.saving ? "Guardando…" : "Guardar"
                            font.family: Theme.font.ui
                            font.pixelSize: root.smallSize
                            font.weight: Theme.font.bold
                            color: Theme.primaryText
                        }

                        MouseArea {
                            id: saveArea
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: root.submitUrl()
                        }
                    }

                    Text {
                        x: 0
                        y: 86
                        width: parent.width
                        height: 16
                        elide: Text.ElideRight
                        text: GoogleCalendar.saveError
                        font.family: Theme.font.ui
                        font.pixelSize: root.smallSize - 1
                        color: Theme.error
                    }
                }
            }

            // ---------- Separador ----------
            Rectangle {
                width: parent.width
                height: 1
                color: Theme.alpha(Theme.primary, 0.35)
            }

            // ---------- Próximos festivos ----------
            Text {
                text: "Próximos festivos"
                font.family: Theme.font.ui
                font.pixelSize: root.smallSize + 1
                font.weight: Theme.font.bold
                color: Theme.surfaceVariantText
            }

            Column {
                width: parent.width
                spacing: Theme.spacing.xs

                Repeater {
                    model: root.nextHolidays

                    Item {
                        id: hRow
                        required property var modelData

                        width: parent.width
                        height: 26

                        Text {
                            id: hDate
                            anchors.left: parent.left
                            anchors.verticalCenter: parent.verticalCenter
                            width: 58
                            text: hRow.modelData.date.getDate() + " " + root.monthsShort[hRow.modelData.date.getMonth()]
                            font.family: Theme.font.clock
                            font.pixelSize: root.listSize
                            font.weight: Theme.font.medium
                            font.features: { "tnum": 1 }
                            color: Theme.primary
                        }

                        Text {
                            anchors.left: hDate.right
                            anchors.right: hWhen.left
                            anchors.rightMargin: Theme.spacing.sm
                            anchors.verticalCenter: parent.verticalCenter
                            elide: Text.ElideRight
                            text: hRow.modelData.name
                            font.family: Theme.font.ui
                            font.pixelSize: root.listSize
                            color: Theme.surfaceText
                        }

                        Text {
                            id: hWhen
                            anchors.right: parent.right
                            anchors.verticalCenter: parent.verticalCenter
                            text: root.whenText(hRow.modelData.date)
                            font.family: Theme.font.ui
                            font.pixelSize: root.smallSize
                            color: Theme.surfaceVariantText
                        }
                    }
                }
            }
        }
    }
}
