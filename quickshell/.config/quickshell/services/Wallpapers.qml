pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import Qt.labs.folderlistmodel

// Fondos de ~/Pictures/Wallpaper y aplicación con awww.
Singleton {
    id: root

    readonly property string dir: Quickshell.env("HOME") + "/Pictures/Wallpaper"
    property string current: ""        // ruta del fondo activo
    property string resolution: ""

    readonly property alias model: folder

    FolderListModel {
        id: folder
        folder: "file://" + root.dir
        nameFilters: ["*.jpg", "*.jpeg", "*.png", "*.webp", "*.JPG", "*.PNG"]
        showDirs: false
        sortField: FolderListModel.Name
    }

    function apply(path: string): void {
        Quickshell.execDetached(["awww", "img", path, "--transition-type", "fade", "--transition-duration", "0.8"]);
        current = path;
    }

    function random(candidates): void {
        if (!candidates || candidates.length === 0) return;
        apply(candidates[Math.floor(Math.random() * candidates.length)]);
    }

    function refresh(): void {
        query.running = true;
    }

    Process {
        id: query
        command: ["awww", "query"]
        stdout: StdioCollector {
            onStreamFinished: {
                const m = text.match(/(\d+x\d+).*image: (.+)/);
                if (m) {
                    root.resolution = m[1];
                    root.current = m[2].trim();
                }
            }
        }
    }

    Component.onCompleted: refresh()
}
