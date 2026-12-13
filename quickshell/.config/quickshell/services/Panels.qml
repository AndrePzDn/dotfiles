pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

// Qué panel está abierto (solo uno a la vez) y control por IPC:
//   qs ipc call panels toggle power|wallpapers|themes|network|notifications
Singleton {
    id: root

    property string current: ""
    property int tab: 0          // pestaña inicial del panel que se abre (red: 0 Wi-Fi, 1 Bluetooth)

    function toggle(name: string): void {
        if (current !== name) tab = 0;
        current = current === name ? "" : name;
    }
    function open(name: string): void {
        current = name;
    }
    function openTab(name: string, t: int): void {
        tab = t;
        current = name;
    }
    function close(): void {
        current = "";
    }

    IpcHandler {
        target: "panels"

        function toggle(name: string): void {
            root.toggle(name);
        }
        function open(name: string): void {
            root.open(name);
        }
        function openTab(name: string, t: int): void {
            root.openTab(name, t);
        }
        function close(): void {
            root.close();
        }
    }
}
