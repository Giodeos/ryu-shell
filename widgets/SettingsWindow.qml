import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import qs.theme
import qs.services
import qs.widgets

// ============================================================
//  Ryu Shell · Panel de ajustes (4.20)
//  No tapa la barra: los cambios se ven en vivo en ella.
//  Se cierra con Esc, con la ✕ o con clic afuera.
//  Mientras hay un módulo de KDE abierto desde el panel, el panel
//  baja de capa (queda detrás como marco) y suelta el teclado.
//  La ventana de KDE tapa la ✕: primero se cierra KDE y luego Ryu.
// ============================================================

PanelWindow {
    id: root

    screen: Quickshell.screens.find(s => s.name === SettingsPanel.screenName) ?? Quickshell.screens[0]
    anchors { top: true; bottom: true; left: true; right: true }
    color: "transparent"
    visible: SettingsPanel.shown
    WlrLayershell.namespace: "ryu-settings"
    WlrLayershell.layer: root.kdeOpen ? WlrLayer.Bottom : WlrLayer.Top
    WlrLayershell.keyboardFocus: SettingsPanel.shown && !root.kdeOpen ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

    readonly property var sections: [
        { id: "appearance", label: "Apariencia" },
        { id: "bar", label: "Barra" },
        { id: "fonts", label: "Textos" },
        { id: "clock", label: "Reloj" },
        { id: "windows", label: "Ventanas" },
        { id: "toggles", label: "Interruptores" },
        { id: "calendar", label: "Calendario" },
        { id: "kde", label: "KDE" }
    ]
    readonly property string section: SettingsPanel.section

    readonly property string repo: "https://github.com/Giodeos/RyuShell"

    // Se cierra el panel para que no tape el navegador (el borrador se conserva)
    function openLink(url) {
        SettingsPanel.close();
        Quickshell.execDetached(["xdg-open", url]);
    }

    // ---------- Módulos de KDE ----------
    // true mientras scripts/ryu-kde-open siga corriendo (ventana de KDE abierta)
    readonly property bool kdeOpen: kdeProc.running
    // Margen entre la ventana de KDE y el borde del panel (arriba, derecha y abajo)
    readonly property int kdeMargin: Theme.spacing.lg

    Process { id: kdeProc }

    // Dónde empieza el panel dentro del monitor. El panel respeta las franjas
    // de reserva de la barra (Exclusion.qml). Los dos lados sin barra reservan
    // lo mismo (el marco de Ryūketsu, o 0 en los flotantes), así que:
    //   f = diferencia en el eje sin barra / 2
    //   lado de la barra = diferencia total en su eje - f
    function panelOrigin() {
        const dw = root.screen.width - root.width;
        const dh = root.screen.height - root.height;
        const pos = Theme.barPosition;
        if (pos === "left" || pos === "right") {
            const f = dh / 2;
            return { x: pos === "left" ? dw - f : f, y: f };
        }
        const f = dw / 2;
        return { x: f, y: pos === "top" ? dh - f : f };
    }

    // Abre un módulo de KDE empezando en la esquina de "item" (el espacio kdeSlot)
    // y ocupando hasta el borde derecho del panel y hasta encima de los botones,
    // con el mismo margen (kdeMargin) arriba, a la derecha y abajo.
    function openKde(module, item) {
        if (kdeProc.running) return;
        const m = root.kdeMargin;
        const s = item.mapToItem(null, 0, 0);
        const t = panel.mapToItem(null, 0, 0);
        const o = root.panelOrigin();
        const x0 = s.x;
        const y0 = t.y + m;
        const x1 = t.x + panel.width - m;
        const y1 = t.y + panel.height - footer.height - m;
        kdeProc.command = [
            Quickshell.shellDir + "/scripts/ryu-kde-open",
            String(Math.round(root.screen.x + o.x + x0)),
            String(Math.round(root.screen.y + o.y + y0)),
            String(Math.max(480, Math.round(x1 - x0))),
            String(Math.max(480, Math.round(y1 - y0))),
            module
        ];
        kdeProc.running = true;
    }

    readonly property var help: ({
        "appearance": "• Los cambios se ven en la vista previa y llegan a la barra con Aplicar.\n"
        + "• Los colores del esquema matugen solo se ven después de Aplicar.\n"
        + "• Si los colores no cambian, elige de nuevo el fondo (Super+Ctrl+W).\n\n",
                                 "bar": "• Elige un diseño y una posición; luego pulsa Aplicar.\n"
                                 + "• Para volver a Ryūketsu arriba: Predeterminados y Aplicar.\n\n",
                                 "general": "Problemas comunes\n"
                                 + "• Vincular un control o audífonos por Bluetooth: pon el dispositivo en modo de emparejar, "
                                 + "señala el ícono de Bluetooth de la barra, pulsa Buscar y luego Emparejar.\n"
                                 + "• Sin sonido o salida equivocada: señala el ícono de volumen y elige la salida.\n"
                                 + "• Sin internet: señala el ícono de red y revisa el cable o el Wi-Fi."
    })

    Rectangle {
        anchors.fill: parent
        color: Theme.alpha(Theme.shadow, 0.35)

        MouseArea {
            anchors.fill: parent
            // Con una ventana de KDE abierta, el panel no se cierra
            onClicked: { if (!root.kdeOpen) SettingsPanel.requestClose(); }
        }
    }

    Item {
        anchors.fill: parent
        focus: true
        Keys.onEscapePressed: {
            if (SettingsPanel.asking) SettingsPanel.asking = false;
            else if (SettingsPanel.helping) SettingsPanel.helping = false;
            else SettingsPanel.requestClose();
        }

        Rectangle {
            id: panel
            anchors.fill: parent
            anchors.margins: Theme.spacing.sm
            radius: Theme.radius.xl
            color: Theme.panelBackground
            border.width: Theme.borderWidth
            border.color: Theme.primary

            MouseArea { anchors.fill: parent }

            Column {
                id: side
                x: Theme.spacing.lg
                y: Theme.spacing.lg
                width: 220
                spacing: Theme.spacing.xs

                RyuText {
                    height: 40
                    text: "Ajustes Ryu"
                    color: Theme.surfaceText
                    size: Theme.font.lg
                    weight: Theme.font.bold
                }

                Repeater {
                    model: root.sections

                    Rectangle {
                        id: entry
                        required property var modelData
                        readonly property bool active: root.section === entry.modelData.id

                        width: side.width
                        height: 38
                        radius: Theme.radius.md
                        color: Theme.alpha(Theme.primary, entry.active ? 0.22 : (hover.containsMouse ? 0.1 : 0))

                        RyuText {
                            x: Theme.spacing.md
                            anchors.verticalCenter: parent.verticalCenter
                            text: entry.modelData.label
                            color: entry.active ? Theme.primary : Theme.surfaceText
                            size: Theme.font.md
                        }

                        MouseArea {
                            id: hover
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: SettingsPanel.section = entry.modelData.id
                        }
                    }
                }
            }

            Rectangle {
                x: side.x + side.width + Theme.spacing.lg
                width: 1
                height: parent.height
                color: Theme.alpha(Theme.primary, 0.35)
            }

            Flickable {
                id: view
                x: side.x + side.width + Theme.spacing.lg + 1
                y: 48
                width: panel.width - x - Theme.spacing.sm
                height: panel.height - y - footer.height
                contentHeight: content.height + Theme.spacing.xl
                boundsBehavior: Flickable.StopAtBounds
                clip: true

                Column {
                    id: content
                    anchors.horizontalCenter: parent.horizontalCenter
                    width: root.section === "fonts" ? view.width - 2 * Theme.spacing.xl : Math.min(1100, view.width - 2 * Theme.spacing.xl)
                    spacing: Theme.spacing.xl

                    // ---------- Vista previa ----------
                    SettingsPreview {
                        visible: root.section === "appearance" || root.section === "bar"
                        anchors.horizontalCenter: parent.horizontalCenter
                        width: Math.min(parent.width, Math.round(view.height * 0.48 * 16 / 9))
                        height: Math.round(width * 9 / 16)
                        virtualWidth: 1280
                        design: SettingsPanel.design
                        position: SettingsPanel.position
                    }

                    // ---------- Apariencia ----------
                    Column {
                        visible: root.section === "appearance"
                        width: parent.width
                        spacing: Theme.spacing.lg

                        SettingsChips {
                            title: "Motivo"
                            current: SettingsPanel.motif
                            options: [{ id: "ryu", label: "Ryu" }, { id: "pacman", label: "Pac-Man" }, { id: "dragon", label: "Dragón/RPG" }]
                            onPicked: id => SettingsPanel.stage("appearance.motif", id)
                        }
                        SettingsChips {
                            title: "Estilo"
                            current: SettingsPanel.surfaceStyle
                            options: [{ id: "glass", label: "Glass" }, { id: "modern", label: "Modern" }, { id: "transparent", label: "Transparent" }]
                            onPicked: id => {
                                SettingsPanel.stage("appearance.surfaceStyle", id);
                                SettingsPanel.stage("appearance.barOpacity", -1);
                            }
                        }
                        SettingsChips {
                            title: "Esquema matugen"
                            current: SettingsPanel.matugenScheme
                            options: [{ id: "vibrant", label: "Vibrant" }, { id: "tonal-spot", label: "Tonal spot" }, { id: "expressive", label: "Expressive" }, { id: "fidelity", label: "Fidelity" }, { id: "content", label: "Content" }]
                            onPicked: id => SettingsPanel.stage("appearance.matugenScheme", id)
                        }
                        SettingsSlider {
                            title: "Opacidad de la barra"
                            percent: SettingsPanel.barOpacityPercent
                            onPicked: v => SettingsPanel.stage("appearance.barOpacity", v)
                        }
                        SettingsSlider {
                            title: "Tinte de la barra"
                            percent: SettingsPanel.barTintPercent
                            onPicked: v => SettingsPanel.stage("appearance.barTintPercent", v)
                        }
                        SettingsSlider {
                            title: "Opacidad de paneles"
                            percent: SettingsPanel.panelOpacityPercent
                            // mínimo 40 % para que el panel siempre se lea
                            onPicked: v => SettingsPanel.stage("appearance.panelOpacity", Math.max(40, v))
                        }
                    }

                    // ---------- Barra ----------
                    Column {
                        visible: root.section === "bar"
                        width: parent.width
                        spacing: Theme.spacing.md

                        RyuText {
                            text: "Diseño"
                            color: Theme.surfaceText
                            size: Theme.font.lg
                        }
                        Row {
                            spacing: Theme.spacing.md
                            Repeater {
                                model: [{ id: "ryuketsu", label: "Ryūketsu" }, { id: "nagare", label: "Nagare" }, { id: "shima", label: "Shima" }, { id: "tama", label: "Tama" }]
                                SettingsTile {
                                    required property var modelData
                                    width: (content.width - 3 * Theme.spacing.md) / 4
                                    label: modelData.label
                                    design: modelData.id
                                    position: SettingsPanel.position
                                    active: SettingsPanel.design === modelData.id
                                    onPicked: SettingsPanel.stage("bar.design", modelData.id)
                                }
                            }
                        }
                        RyuText {
                            text: "Posición"
                            color: Theme.surfaceText
                            size: Theme.font.lg
                        }
                        Row {
                            spacing: Theme.spacing.md
                            Repeater {
                                model: [{ id: "top", label: "Arriba" }, { id: "bottom", label: "Abajo" }, { id: "left", label: "Izquierda" }, { id: "right", label: "Derecha" }]
                                SettingsTile {
                                    required property var modelData
                                    width: (content.width - 3 * Theme.spacing.md) / 4
                                    label: modelData.label
                                    design: SettingsPanel.design
                                    position: modelData.id
                                    active: SettingsPanel.position === modelData.id
                                    onPicked: SettingsPanel.stage("bar.position", modelData.id)
                                }
                            }
                        }
                    }

                    // ---------- Textos ----------
                    Row {
                        visible: root.section === "fonts"
                        width: parent.width
                        spacing: Theme.spacing.xl

                        Column {
                            id: textControls
                            width: 560
                            spacing: Theme.spacing.lg

                            SettingsDropdown {
                                title: "Fuente"
                                current: SettingsPanel.textMode
                                options: [{ id: "ryu", label: "Ryu Shell" }, { id: "kde", label: "Seguir a KDE" }]
                                onPicked: id => SettingsPanel.stage("fonts.mode", id)
                            }
                            SettingsDropdown {
                                visible: SettingsPanel.textMode === "ryu"
                                title: "Tipo de letra"
                                current: SettingsPanel.textFamily
                                options: [{ id: "Space Grotesk", label: "Space Grotesk", font: "Space Grotesk" }, { id: "Outfit", label: "Outfit", font: "Outfit" }, { id: "Rubik", label: "Rubik", font: "Rubik" }, { id: "Inter", label: "Inter", font: "Inter" }]
                                onPicked: id => SettingsPanel.stage("fonts.ui", id)
                            }
                            RyuText {
                                visible: SettingsPanel.textMode === "kde"
                                // Empieza donde empieza la caja de la lista desplegable (170 px)
                                x: 170
                                width: parent.width - 170
                                wrapMode: Text.WordWrap
                                text: "Usa la fuente de KDE: " + Theme.kdeFamily + ". Si la cambias en KDE, aquí se actualiza sola."
                                color: Theme.surfaceVariantText
                                size: Theme.font.md
                            }
                            SettingsButton {
                                visible: SettingsPanel.textMode === "kde"
                                x: 170
                                label: "Abrir ajustes de KDE"
                                onClicked: root.openKde("kcm_fonts", kdeSlot)
                            }
                            SettingsSlider {
                                title: "Tamaño"
                                percent: Math.round((SettingsPanel.textScale - 80) * 2)
                                valueText: SettingsPanel.textScale + " %"
                                onPicked: v => SettingsPanel.stage("fonts.scale", 80 + Math.round(v / 2))
                            }
                            SettingsDropdown {
                                title: "Grosor"
                                current: SettingsPanel.textBold ? "on" : "off"
                                options: [{ id: "off", label: "Normal" }, { id: "on", label: "Negrita" }]
                                onPicked: id => SettingsPanel.stage("fonts.bold", id === "on")
                            }
                            SettingsDropdown {
                                title: "Estilo"
                                current: SettingsPanel.textItalic ? "on" : "off"
                                options: [{ id: "off", label: "Normal" }, { id: "on", label: "Cursiva" }]
                                onPicked: id => SettingsPanel.stage("fonts.italic", id === "on")
                            }
                            SettingsSlider {
                                title: "Espaciado"
                                percent: Math.round(SettingsPanel.textSpacing / 3 * 100)
                                valueText: SettingsPanel.textSpacing.toFixed(1) + " px"
                                onPicked: v => SettingsPanel.stage("fonts.spacing", Math.round(v * 0.3) / 10)
                            }
                        }

                        Item {
                            id: kdeSlot
                            // Espacio reservado a la derecha: las ventanas en miniatura y, en modo KDE,
                            // la ventana de ajustes de KDE se abre justo encima.
                            width: Math.max(480, parent.width - textControls.width - parent.spacing)
                            height: texts.height

                            SettingsTextWindows {
                                id: texts
                                width: kdeSlot.width
                            }
                        }
                    }

                    RyuText {
                        visible: root.section !== "fonts" && root.section !== "appearance" && root.section !== "bar"
                        text: "Esta sección llega en un próximo paso."
                        color: Theme.surfaceVariantText
                        size: Theme.font.md
                    }
                }
            }

            Text {
                // Queda dentro del área que tapa la ventana de KDE
                // (kdeMargin + sm desde el borde de arriba y el derecho).
                anchors.top: parent.top
                anchors.right: parent.right
                anchors.topMargin: root.kdeMargin + Theme.spacing.sm
                anchors.rightMargin: root.kdeMargin + Theme.spacing.sm
                text: "✕"
                color: close.containsMouse ? Theme.primary : Theme.surfaceVariantText
                font.pixelSize: Theme.font.lg

                MouseArea {
                    id: close
                    anchors.fill: parent
                    anchors.margins: -6
                    enabled: !root.kdeOpen
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: SettingsPanel.requestClose()
                }
            }

            // ---------- Botones ----------
            Item {
                id: footer
                readonly property bool saves: root.section === "fonts" || root.section === "appearance" || root.section === "bar"
                x: side.x + side.width + Theme.spacing.lg + 1
                y: panel.height - height
                width: panel.width - x
                height: 64

                Rectangle {
                    width: parent.width
                    height: 1
                    color: Theme.alpha(Theme.primary, 0.35)
                }

                Row {
                    x: Theme.spacing.lg
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: Theme.spacing.sm

                    SettingsButton {
                        label: "Ayuda"
                        onClicked: SettingsPanel.helping = true
                    }
                    SettingsButton {
                        visible: footer.saves
                        label: "Descartar"
                        enabled: SettingsPanel.dirty
                        onClicked: SettingsPanel.discard()
                    }
                    SettingsButton {
                        visible: footer.saves
                        label: "Predeterminados"
                        onClicked: SettingsPanel.defaults()
                    }
                }

                SettingsButton {
                    visible: footer.saves || SettingsPanel.dirty
                    anchors.right: parent.right
                    anchors.rightMargin: Theme.spacing.lg
                    anchors.verticalCenter: parent.verticalCenter
                    label: "Aplicar"
                    primary: true
                    enabled: SettingsPanel.dirty
                    onClicked: SettingsPanel.apply()
                }
            }

            // ---------- Aviso al cerrar / Ayuda ----------
            Rectangle {
                anchors.fill: parent
                radius: panel.radius
                visible: SettingsPanel.asking || SettingsPanel.helping
                color: Theme.alpha(Theme.shadow, 0.55)

                MouseArea { anchors.fill: parent; hoverEnabled: true }

                Rectangle {
                    anchors.centerIn: parent
                    width: Math.min(620, parent.width - 48)
                    height: dialog.height + 2 * Theme.spacing.xl
                    radius: Theme.radius.xl
                    color: Theme.surfaceContainerHigh
                    border.width: 1
                    border.color: Theme.primary

                    Column {
                        id: dialog
                        x: Theme.spacing.xl
                        y: Theme.spacing.xl
                        width: parent.width - 2 * Theme.spacing.xl
                        spacing: Theme.spacing.lg

                        RyuText {
                            width: parent.width
                            text: SettingsPanel.asking ? "Hay cambios sin aplicar" : "Ayuda"
                            color: Theme.surfaceText
                            size: Theme.font.lg
                            weight: Theme.font.bold
                        }
                        RyuText {
                            width: parent.width
                            wrapMode: Text.WordWrap
                            lineHeight: 1.3
                            text: SettingsPanel.asking ? "¿Qué quieres hacer antes de cerrar?"
                            : (root.help[root.section] ?? "") + root.help.general
                            color: Theme.surfaceText
                            size: Theme.font.md
                        }
                        RyuText {
                            visible: !SettingsPanel.asking
                            width: parent.width
                            wrapMode: Text.WrapAnywhere
                            lineHeight: 1.3
                            text: "Repositorio de Ryu Shell:\n" + root.repo
                            color: Theme.primary
                            size: Theme.font.md

                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: root.openLink(root.repo)
                            }
                        }
                        Row {
                            anchors.right: parent.right
                            spacing: Theme.spacing.sm

                            SettingsButton {
                                visible: !SettingsPanel.asking
                                label: "Reportar o comentar"
                                onClicked: root.openLink(root.repo + "/issues/new")
                            }

                            SettingsButton {
                                visible: SettingsPanel.asking
                                label: "Cancelar"
                                onClicked: SettingsPanel.asking = false
                            }
                            SettingsButton {
                                visible: SettingsPanel.asking
                                label: "Descartar"
                                onClicked: { SettingsPanel.discard(); SettingsPanel.close(); }
                            }
                            SettingsButton {
                                visible: SettingsPanel.asking
                                label: "Aplicar"
                                primary: true
                                onClicked: { if (SettingsPanel.apply()) SettingsPanel.close(); }
                            }
                            SettingsButton {
                                visible: !SettingsPanel.asking
                                label: "Entendido"
                                primary: true
                                onClicked: SettingsPanel.helping = false
                            }
                        }
                    }
                }
            }
        }
    }
}
