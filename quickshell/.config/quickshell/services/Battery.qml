pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Services.UPower

// Avisos de batería al descargarse. Cada nivel avisa una sola vez y se rearma
// al cargar o al subir 5 puntos por encima de su umbral.
Singleton {
    id: root

    // de mayor a menor: {at: umbral %, title: título del aviso}
    readonly property var levels: [
        { at: 25, title: "Batería baja" },
        { at: 15, title: "Batería crítica" }
    ]
    property var armed: ({ "25": true, "15": true })

    readonly property var dev: UPower.displayDevice
    readonly property real percent: dev && dev.ready ? Math.round(dev.percentage * (dev.percentage <= 1 ? 100 : 1)) : -1
    readonly property bool discharging: dev && dev.ready && dev.state === UPowerDeviceState.Discharging

    function evaluate(): void {
        if (percent < 0) return;
        const next = Object.assign({}, armed);
        // si ya estás por debajo de varios niveles, avisa solo del más bajo alcanzado
        let fire = null;
        for (const lv of levels) {
            const key = String(lv.at);
            if (discharging && percent <= lv.at) {
                if (next[key]) {
                    next[key] = false;
                    fire = lv;
                }
            } else if (!discharging || percent > lv.at + 5) {
                next[key] = true;
            }
        }
        armed = next;
        if (fire) {
            Quickshell.execDetached([
                "notify-send", "-a", "Batería", "-i", "battery-caution", "-u", "critical",
                fire.title + " (" + percent + "%)", "Conecta el cargador"
            ]);
        }
    }

    onPercentChanged: evaluate()
    onDischargingChanged: evaluate()
    Component.onCompleted: evaluate()
}
