import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.theme
import qs.services
import qs.widgets

// ============================================================
//  Ryu Shell · Panel de ajustes (4.20)
//  No tapa la barra: los cambios se ven en vivo en ella.
//  Se cierra con Esc, con la ✕ o con clic afuera.
// ============================================================

PanelWindow {
    id: root

    screen: Quickshell.screens.find(s => s.name === SettingsPanel.screenName) ?? Quickshell.screens[0]
    anchors { top: true; bottom: true; left: true; right: true }
    color: "transparent"
    visible: SettingsPanel.shown
    WlrLayershell.namespace: "ryu-settings"
    WlrLayershell.layer: WlrLayer.Top
    WlrLayershell.keyboardFocus: SettingsPanel.shown ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

    readonly property var sections: [
        { id: "appearance", label: "Apariencia" },
        { id: "bar", label: "Barra" },
        { id: "fonts", label: "Fuentes" },
        { id: "clock", label: "Reloj" },
        { id: "windows", label: "Ventanas" },
        { id: "toggles", label: "Interruptores" },
        { id: "calendar", label: "Calendario" },
        { id: "kde", label: "KDE" }
    ]
    readonly property string section: SettingsPanel.section

    readonly property string repo: "https://github.com/Giodeos/ryu-shell"

    // Se cierra el panel para que no tape el navegador (el borrador se conserva)
    function openLink(url) {
        SettingsPanel.close();
        Quickshell.execDetached(["xdg-open", url]);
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
            onClicked: SettingsPanel.requestClose()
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

                Text {
                    height: 40
                    text: "Ajustes Ryu"
                    color: Theme.surfaceText
                    font.family: Theme.font.ui
                    font.pixelSize: Theme.font.lg
                    font.weight: Theme.font.bold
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

                        Text {
                            x: Theme.spacing.md
                            anchors.verticalCenter: parent.verticalCenter
                            text: entry.modelData.label
                            color: entry.active ? Theme.primary : Theme.surfaceText
                            font.family: Theme.font.ui
                            font.pixelSize: Theme.font.md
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
                    width: Math.min(1100, view.width - 2 * Theme.spacing.xl)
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

                        Text {
                            text: "Diseño"
                            color: Theme.surfaceText
                            font.family: Theme.font.ui
                            font.pixelSize: Theme.font.lg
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
                        Text {
                            text: "Posición"
                            color: Theme.surfaceText
                            font.family: Theme.font.ui
                            font.pixelSize: Theme.font.lg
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

                    Text {
                        visible: root.section !== "appearance" && root.section !== "bar"
                        text: "Esta sección llega en un próximo paso."
                        color: Theme.surfaceVariantText
                        font.family: Theme.font.ui
                        font.pixelSize: Theme.font.md
                    }
                }
            }

            Text {
                anchors.top: parent.top
                anchors.right: parent.right
                anchors.margins: Theme.spacing.md
                text: "✕"
                color: close.containsMouse ? Theme.primary : Theme.surfaceVariantText
                font.pixelSize: Theme.font.lg

                MouseArea {
                    id: close
                    anchors.fill: parent
                    anchors.margins: -6
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: SettingsPanel.requestClose()
                }
            }

            // ---------- Botones ----------
            Item {
                id: footer
                readonly property bool saves: root.section === "appearance" || root.section === "bar"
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

                        Text {
                            width: parent.width
                            text: SettingsPanel.asking ? "Hay cambios sin aplicar" : "Ayuda"
                            color: Theme.surfaceText
                            font.family: Theme.font.ui
                            font.pixelSize: Theme.font.lg
                            font.weight: Theme.font.bold
                        }
                        Text {
                            width: parent.width
                            wrapMode: Text.WordWrap
                            lineHeight: 1.3
                            text: SettingsPanel.asking ? "¿Qué quieres hacer antes de cerrar?"
                                : (root.help[root.section] ?? "") + root.help.general
                            color: Theme.surfaceText
                            font.family: Theme.font.ui
                            font.pixelSize: Theme.font.md
                        }
                        Text {
                            visible: !SettingsPanel.asking
                            width: parent.width
                            wrapMode: Text.WrapAnywhere
                            lineHeight: 1.3
                            text: "Repositorio de Ryu Shell:\n" + root.repo
                            color: Theme.primary
                            font.family: Theme.font.ui
                            font.pixelSize: Theme.font.md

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
