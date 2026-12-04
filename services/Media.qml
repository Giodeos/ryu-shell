pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Services.Mpris

// ============================================================
//  Ryu Shell · Reproductor de música (4.12) · estado
//  Elige a quién controlar (MPRIS), en este orden:
//    1. Spotify sonando
//    2. cualquier otra app sonando
//    3. Spotify en pausa
//    4. la primera que haya
// ============================================================

Singleton {
    id: root

    readonly property var player: {
        const list = Mpris.players.values;
        const isSpotify = p => (p.dbusName || "").toLowerCase().indexOf("spotify") >= 0;
        return list.find(p => isSpotify(p) && p.isPlaying)
            || list.find(p => p.isPlaying)
            || list.find(p => isSpotify(p))
            || list[0]
            || null;
    }
}
