//@ pragma UseQApplication
import QtQuick
import Quickshell
import qs.theme
import qs.modules.bar
import qs.widgets

// ============================================================
//  Ryu Shell · Archivo principal
//  Una barra en cada pantalla (KTC y TV). El diseño (Nagare, Shima, Tama
//  o D) y la posición salen de settings.json → "bar".
// ============================================================

ShellRoot {
    Variants {
        model: Quickshell.screens

        Bar {}
    }

    // Rueda del dragón (menú de apagado, Super+X)
    PowerMenu {}

    // Selector de fondos (Super+Ctrl+W)
    WallpaperSelector {}

    // Lanzador de apps (Super+Space)
    LauncherWindow {}

    // Overview de escritorios (Super+Tab)
    OverviewWindow {}

    // Ajustes de Ryu Shell (logo de la barra)
    SettingsWindow {}

    // Menú de pantallas (Super+P)
    DisplaysMenu {}
    // Transición del Modo Gaming (Super+Ctrl+G)
    GamingTransition {}
}