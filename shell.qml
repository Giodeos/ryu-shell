//@ pragma UseQApplication
import QtQuick
import Quickshell
import qs.theme
import qs.modules.bar

// ============================================================
//  Ryu Shell · Archivo principal
//  Una barra en cada pantalla (KTC y TV).
// ============================================================

ShellRoot {
    Variants {
        model: Quickshell.screens

        Bar {}
    }
}