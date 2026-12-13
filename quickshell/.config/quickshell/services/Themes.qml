pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

// Lista de temas y aplicación con `theme-apply`.
Singleton {
    id: root

    property var themes: []      // [{id, name, colors, ansi}]
    property string current: ""

    function apply(id: string): void {
        Quickshell.execDetached(["theme-apply", id]);
        current = id;
    }

    function refresh(): void {
        list.running = true;
        cur.running = true;
    }

    Process {
        id: list
        command: ["theme-apply", "--json"]
        stdout: StdioCollector {
            onStreamFinished: {
                try { root.themes = JSON.parse(text); } catch (e) { console.warn("Themes:", e); }
            }
        }
    }
    Process {
        id: cur
        command: ["theme-apply"]
        stdout: StdioCollector { onStreamFinished: root.current = text.trim() }
    }

    Component.onCompleted: refresh()
}
