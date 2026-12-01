import QtQuick
import QtQuick.Shapes
import Quickshell
import Quickshell.Wayland
import qs.theme
import qs.widgets

// ============================================================
//  Ryu Shell · Diseño D · Marco vivo (por defecto)
//  Una capa del tamaño de la pantalla que dibuja el marco:
//  la barra en el borde elegido y bordes finos en los otros
//  tres, con esquinas internas curvas y borde de color.
//
//  Menú del sistema: al pasar el mouse por pulso, volumen,
//  Bluetooth o red, los íconos se esconden, las pestañas se
//  dibujan en la barra (creciendo hacia el lado contrario al
//  logo) y el panel se estira desde la barra hacia el
//  escritorio. Todo es UNA sola forma: sin uniones ni líneas.
//  Se recoge 350 ms después de sacar el mouse de la zona de
//  pestañas y del panel.
//
//  Calendario (4.7): al pasar el mouse por el reloj sale otra
//  bolsa del marco, centrada bajo el reloj, que crece desde el
//  centro. Clic en el reloj → queda fijo hasta otro clic.
//  Calendario y menú del sistema no se abren a la vez.
//
//  El borde es una franja rellena entre dos contornos
//  paralelos (no un trazo): mismo grosor en rectas y curvas.
//
//  Solo la barra y los paneles abiertos reciben clics; el
//  resto deja pasar el mouse a las ventanas.
// ============================================================

PanelWindow {
    id: root

    required property var modelData
    screen: modelData

    // ---------- Medidas (salen del tema) ----------
    readonly property string pos: Theme.barPosition
    readonly property bool vertical: Theme.barVertical
    readonly property int barSize: Theme.size.barHeight
    readonly property int thin: Theme.size.frame
    readonly property int innerRadius: Theme.radius.xl
    readonly property int margin: Theme.spacing.lg

    readonly property int edgeTop: pos === "top" ? barSize : thin
    readonly property int edgeBottom: pos === "bottom" ? barSize : thin
    readonly property int edgeLeft: pos === "left" ? barSize : thin
    readonly property int edgeRight: pos === "right" ? barSize : thin

    // ---------- Menú del sistema: estado ----------
    property bool menuShown: false
    property string menuTab: "pul"
    property real progress: root.menuShown ? 1 : 0
    Behavior on progress {
        NumberAnimation { duration: Theme.anim.slow; easing.type: Theme.anim.easing }
    }

    readonly property bool menuWanted: zoneHover.hovered || drawerHover.hovered

    function openMenu(key) {
        closeTimer.stop();
        // El calendario se cierra (y se suelta si estaba fijo)
        calCloseTimer.stop();
        clock.pinned = false;
        root.calShown = false;
        root.menuTab = key;
        root.menuShown = true;
    }

    onMenuWantedChanged: {
        if (root.menuWanted) closeTimer.stop();
        else if (root.menuShown) closeTimer.restart();
    }

    Timer {
        id: closeTimer
        interval: 350
        onTriggered: root.menuShown = false
    }

    // ---------- Calendario: estado ----------
    property bool calShown: false
    property real calProgress: root.calShown ? 1 : 0
    Behavior on calProgress {
        NumberAnimation { duration: Theme.anim.slow; easing.type: Theme.anim.easing }
    }

    readonly property bool calWanted: clock.hovered || calHover.hovered || clock.pinned

    onCalWantedChanged: {
        if (root.calWanted) {
            calCloseTimer.stop();
            // El menú del sistema se cierra
            closeTimer.stop();
            root.menuShown = false;
            root.calShown = true;
        } else if (root.calShown) {
            calCloseTimer.restart();
        }
    }

    Timer {
        id: calCloseTimer
        interval: 350
        onTriggered: root.calShown = false
    }

    // ---------- Menú del sistema: medidas ----------
    readonly property int pad: Theme.spacing.lg
    readonly property int logoGap: 40

    // Inicio del logo, medido a lo largo de la barra
    readonly property real logoStart: root.vertical
        ? endSection.y + indicators.y + indicators.logoItem.y
        : endSection.x + indicators.x + indicators.logoItem.x

    readonly property real tabsLength: root.vertical ? tabs.implicitHeight : tabs.implicitWidth
    readonly property real menuEnd: root.logoStart - root.logoGap

    // Largo (a lo largo de la barra) y fondo (hacia el escritorio) del panel
    readonly property real targetAlong: root.vertical
        ? Math.max(root.tabsLength, page.implicitHeight + root.pad * 2)
        : Math.max(root.tabsLength, page.implicitWidth + root.pad * 2)
    readonly property real targetDepth: root.vertical
        ? page.implicitWidth + root.pad * 2
        : page.implicitHeight + root.pad * 2

    property real along: root.targetAlong
    property real depth: root.targetDepth
    Behavior on along { NumberAnimation { duration: Theme.anim.normal; easing.type: Theme.anim.easing } }
    Behavior on depth { NumberAnimation { duration: Theme.anim.normal; easing.type: Theme.anim.easing } }

    readonly property real drawerDepth: root.progress * root.depth
    readonly property real drawerA1: root.menuEnd
    readonly property real drawerA0: root.menuEnd - root.progress * root.along

    // ---------- Calendario: medidas ----------
    // Centro del reloj a lo largo de la barra
    readonly property real calCenter: root.vertical ? clock.y + clock.height / 2
                                                    : clock.x + clock.width / 2
    readonly property real calAlong: root.vertical ? calPage.implicitHeight + root.pad * 2
                                                   : calPage.implicitWidth + root.pad * 2
    readonly property real calDepth: root.vertical ? calPage.implicitWidth + root.pad * 2
                                                   : calPage.implicitHeight + root.pad * 2

    readonly property real calDepthNow: root.calProgress * root.calDepth
    readonly property real calA0: root.calCenter - root.calProgress * root.calAlong / 2
    readonly property real calA1: root.calCenter + root.calProgress * root.calAlong / 2

    // Opacidad del relleno: pasa a sólido con cualquier panel abierto
    readonly property real solidness: Math.max(root.progress, root.calProgress)

    // ---------- Ventana ----------
    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }

    exclusionMode: ExclusionMode.Ignore
    color: "transparent"
    mask: Region {
        Region { item: barArea }
        Region { item: drawerBox }
        Region { item: calBox }
    }

    WlrLayershell.namespace: "dock"
    WlrLayershell.layer: WlrLayer.Top
    WlrLayershell.keyboardFocus: root.menuShown && root.menuTab === "net" ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None

    // ---------- Contorno del hueco interior (con las bolsas) ----------
    // inset = cuánto se mete el contorno hacia dentro del hueco.
    //   0      → borde exterior del hueco (relleno de la barra)
    //   grosor → contorno paralelo; entre los dos queda el borde.
    // Cada curva ajusta su radio para que la franja sea pareja.
    // En el borde de la barra puede haber dos bolsas (menú del
    // sistema y calendario); se dibujan en orden y sin pisarse.
    function innerPath(inset) {
        const W = frame.width, H = frame.height;
        const L = root.edgeLeft + inset, T = root.edgeTop + inset;
        const R = W - root.edgeRight - inset, B = H - root.edgeBottom - inset;
        const r = root.innerRadius - inset;
        const n = v => v.toFixed(2);

        // Una bolsa (s = distancia desde el inicio del borde, d = fondo)
        function bump(S, e, nv, s0, s1, d, len, minS) {
            if (d < 0.5 || s1 - s0 < 1) return { p: "", end: minS };
            const f0 = Math.min(12, d / 2);
            const rb0 = Math.min(12, d / 2, (s1 - s0) / 2);
            const f = Math.max(0.01, f0 - inset);     // curva de unión (se cierra hacia el hueco)
            const rb = rb0 + inset;                   // esquinas del fondo (se abren hacia el hueco)
            s0 -= inset;
            s1 += inset;
            s0 = Math.max(s0, r + f, minS + f);
            s1 = Math.min(s1, len - r - f);
            if (s1 <= s0) return { p: "", end: minS };
            const Q = (s, t) => n(S[0] + e[0] * s + nv[0] * t) + "," + n(S[1] + e[1] * s + nv[1] * t);
            const p = " L" + Q(s0 - f, 0)
                    + " A" + n(f) + "," + n(f) + " 0 0 1 " + Q(s0, f)
                    + " L" + Q(s0, d - rb)
                    + " A" + n(rb) + "," + n(rb) + " 0 0 0 " + Q(s0 + rb, d)
                    + " L" + Q(s1 - rb, d)
                    + " A" + n(rb) + "," + n(rb) + " 0 0 0 " + Q(s1, d - rb)
                    + " L" + Q(s1, f)
                    + " A" + n(f) + "," + n(f) + " 0 0 1 " + Q(s1 + f, 0);
            return { p: p, end: s1 + f };
        }

        // Todas las bolsas del borde, en el orden en que se recorre
        // base = punto donde empieza el borde; rev = se recorre al revés
        function bumps(S, e, nv, len, base, rev) {
            const list = [
                { a0: root.drawerA0, a1: root.drawerA1, d: root.drawerDepth },
                { a0: root.calA0, a1: root.calA1, d: root.calDepthNow }
            ].map(o => rev ? { s0: base - o.a1, s1: base - o.a0, d: o.d }
                           : { s0: o.a0 - base, s1: o.a1 - base, d: o.d });
            list.sort((p, q) => p.s0 - q.s0);
            let out = "", minS = -1e9;
            for (let i = 0; i < list.length; i++) {
                const b = bump(S, e, nv, list[i].s0, list[i].s1, list[i].d, len, minS);
                out += b.p;
                minS = b.end;
            }
            return out;
        }

        let p = "M" + n(L + r) + "," + n(T);
        if (root.pos === "top") p += bumps([L, T], [1, 0], [0, 1], R - L, L, false);
        p += " L" + n(R - r) + "," + n(T) + " A" + n(r) + "," + n(r) + " 0 0 1 " + n(R) + "," + n(T + r);
        if (root.pos === "right") p += bumps([R, T], [0, 1], [-1, 0], B - T, T, false);
        p += " L" + n(R) + "," + n(B - r) + " A" + n(r) + "," + n(r) + " 0 0 1 " + n(R - r) + "," + n(B);
        if (root.pos === "bottom") p += bumps([R, B], [-1, 0], [0, -1], R - L, R, true);
        p += " L" + n(L + r) + "," + n(B) + " A" + n(r) + "," + n(r) + " 0 0 1 " + n(L) + "," + n(B - r);
        if (root.pos === "left") p += bumps([L, B], [0, -1], [1, 0], B - T, B, true);
        p += " L" + n(L) + "," + n(T + r) + " A" + n(r) + "," + n(r) + " 0 0 1 " + n(L + r) + "," + n(T) + " Z";
        return p;
    }

    // ---------- Marco ----------
    Shape {
        id: frame
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer

        readonly property string outerHole: root.innerPath(0)
        readonly property string innerHole: root.innerPath(Theme.borderWidth)

        // Relleno: toda la pantalla menos el hueco interior
        ShapePath {
            fillColor: Theme.mix(Theme.barBackground, Theme.barSolid, root.solidness)
            strokeColor: "transparent"
            fillRule: ShapePath.OddEvenFill
            PathSvg {
                path: "M0,0 L" + frame.width + ",0 L" + frame.width + "," + frame.height
                      + " L0," + frame.height + " Z " + frame.outerHole
            }
        }

        // Borde de color: franja rellena entre los dos contornos
        ShapePath {
            fillColor: Theme.barBorder
            strokeColor: "transparent"
            fillRule: ShapePath.OddEvenFill
            PathSvg { path: frame.outerHole + " " + frame.innerHole }
        }
    }

    // ---------- Barra (zona que recibe clics) ----------
    Item {
        id: barArea
        x: root.pos === "right" ? frame.width - root.barSize : 0
        y: root.pos === "bottom" ? frame.height - root.barSize : 0
        width: root.vertical ? root.barSize : frame.width
        height: root.vertical ? frame.height : root.barSize

        // Inicio (izquierda o arriba): escritorios
        BarSection {
            id: startSection
            vertical: root.vertical

            x: root.vertical ? Math.round((barArea.width - width) / 2) : root.margin
            y: root.vertical ? root.margin : Math.round((barArea.height - height) / 2)

            Workspaces {
                screenName: root.modelData.name
                vertical: root.vertical
            }
        }

        // Centro: reloj (hover → calendario, clic → fijo)
        Clock {
            id: clock
            open: root.calShown
            anchors.centerIn: parent
            vertical: root.vertical
        }

        // Final (derecha o abajo): indicadores del sistema
        BarSection {
            id: endSection
            vertical: root.vertical

            x: root.vertical ? Math.round((barArea.width - width) / 2) : barArea.width - width - root.margin
            y: root.vertical ? barArea.height - height - root.margin : Math.round((barArea.height - height) / 2)

            SystemIndicators {
                id: indicators
                vertical: root.vertical
                collapsed: root.menuShown || root.progress > 0.01
                onIconHovered: key => root.openMenu(key)
            }
        }

        // Zona del menú en la barra: desde la primera pestaña hasta el logo.
        // Las pestañas van DENTRO, así el mouse sobre ellas cuenta como zona.
        Item {
            id: zone
            enabled: root.menuShown
            visible: root.progress > 0.01

            readonly property real a0: root.menuEnd - root.progress * root.tabsLength
            x: root.vertical ? 0 : zone.a0
            y: root.vertical ? zone.a0 : 0
            width: root.vertical ? barArea.width : root.logoStart - zone.a0
            height: root.vertical ? root.logoStart - zone.a0 : barArea.height

            HoverHandler { id: zoneHover }

            // Pestañas: crecen desde el logo hacia el otro lado
            Item {
                id: tabsBox
                clip: true
                opacity: root.progress

                readonly property real len: root.progress * root.tabsLength
                x: root.vertical ? Math.round((zone.width - tabs.width) / 2) : 0
                y: root.vertical ? 0 : Math.round((zone.height - tabs.height) / 2)
                width: root.vertical ? tabs.width : tabsBox.len
                height: root.vertical ? tabsBox.len : tabs.height

                SystemMenuTabs {
                    id: tabs
                    vertical: root.vertical
                    current: root.menuTab
                    onSelected: key => root.menuTab = key
                    // Pegadas al final (lado del logo)
                    x: root.vertical ? 0 : tabsBox.width - width
                    y: root.vertical ? tabsBox.height - height : 0
                }
            }
        }
    }

    // ---------- Panel del sistema (bolsa del marco) ----------
    Item {
        id: drawerBox
        clip: true
        visible: root.progress > 0.01

        readonly property real alongLen: root.drawerA1 - root.drawerA0
        x: root.pos === "left" ? root.edgeLeft
         : root.pos === "right" ? frame.width - root.edgeRight - root.drawerDepth
         : root.drawerA0
        y: root.pos === "top" ? root.edgeTop
         : root.pos === "bottom" ? frame.height - root.edgeBottom - root.drawerDepth
         : root.drawerA0
        width: root.vertical ? root.drawerDepth : drawerBox.alongLen
        height: root.vertical ? drawerBox.alongLen : root.drawerDepth

        HoverHandler { id: drawerHover }

        SystemMenuPage {
            id: page
            current: root.menuTab
            contentWidth: root.vertical ? 358 : root.tabsLength - root.pad * 2
            opacity: root.progress

            // Pegada al lado de la barra y al lado del logo
            x: root.pos === "right" ? drawerBox.width - root.pad - width
             : root.vertical ? root.pad
             : drawerBox.width - root.pad - width
            y: root.pos === "bottom" ? drawerBox.height - root.pad - height
             : root.vertical ? drawerBox.height - root.pad - height
             : root.pad
        }
    }

    // ---------- Calendario (bolsa del marco, centrada en el reloj) ----------
    Item {
        id: calBox
        clip: true
        visible: root.calProgress > 0.01

        readonly property real alongLen: root.calA1 - root.calA0
        x: root.pos === "left" ? root.edgeLeft
         : root.pos === "right" ? frame.width - root.edgeRight - root.calDepthNow
         : root.calA0
        y: root.pos === "top" ? root.edgeTop
         : root.pos === "bottom" ? frame.height - root.edgeBottom - root.calDepthNow
         : root.calA0
        width: root.vertical ? root.calDepthNow : calBox.alongLen
        height: root.vertical ? calBox.alongLen : root.calDepthNow

        HoverHandler { id: calHover }

        CalendarPage {
            id: calPage
            open: root.calShown
            opacity: root.calProgress

            // Centrado a lo largo de la barra, pegado al lado de la barra
            x: root.pos === "left" ? root.pad
             : root.pos === "right" ? calBox.width - root.pad - width
             : Math.round((calBox.width - width) / 2)
            y: root.pos === "top" ? root.pad
             : root.pos === "bottom" ? calBox.height - root.pad - height
             : Math.round((calBox.height - height) / 2)
        }
    }
}