pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

// Historial de cliphist: lista, copiar y borrar entradas.
Singleton {
    id: root

    property var entries: []     // [{raw, id, text, image}]
    readonly property int limit: 100
    readonly property string thumbDir: Quickshell.env("HOME") + "/.cache/quickshell/clipboard"
    property int thumbsReady: 0   // sube cuando terminan de generarse las miniaturas
    readonly property int maxThumbs: 30

    function refresh(): void {
        list.running = true;
    }

    function copy(entry): void {
        Quickshell.execDetached(["sh", "-c", "printf '%s' \"$1\" | cliphist decode | wl-copy", "_", entry.raw]);
    }

    function remove(entry): void {
        Quickshell.execDetached(["sh", "-c", "printf '%s\\n' \"$1\" | cliphist delete", "_", entry.raw]);
        entries = entries.filter(e => e.raw !== entry.raw);
    }

    Process {
        id: thumbs
        onRunningChanged: if (!running) root.thumbsReady++
    }

    Process {
        id: list
        command: ["sh", "-c", "cliphist list | head -n " + root.limit]
        stdout: StdioCollector {
            onStreamFinished: {
                const out = [];
                for (const line of text.split("\n")) {
                    if (!line) continue;
                    const tab = line.indexOf("\t");
                    const body = tab >= 0 ? line.slice(tab + 1) : line;
                    const img = /^\[\[ binary data .*(png|jpg|jpeg|webp|bmp|gif)/i.test(body);
                    out.push({
                        raw: line,
                        id: tab >= 0 ? line.slice(0, tab) : "",
                        text: img ? "Imagen · " + body.replace(/^\[\[ binary data /, "").replace(/ \]\]$/, "") : body.replace(/\s+/g, " ").trim(),
                        image: img
                    });
                }
                // miniatura (archivo en caché) para las imágenes más recientes
                let n = 0;
                for (const e of out) {
                    if (e.image && n < root.maxThumbs) { e.thumb = "file://" + root.thumbDir + "/" + e.id; n++; }
                    else e.thumb = "";
                }
                root.entries = out;
                const ids = out.filter(e => e.thumb !== "").map(e => e.id);
                thumbs.command = ["sh", "-c",
                    "d=\"$1\"; shift; mkdir -p \"$d\"; " +
                    "for id in \"$@\"; do [ -s \"$d/$id\" ] || cliphist decode \"$id\" > \"$d/$id\" 2>/dev/null; done; " +
                    // limpia miniaturas de entradas que ya no existen
                    "for f in \"$d\"/*; do [ -e \"$f\" ] || continue; b=$(basename \"$f\"); keep=0; " +
                    "for id in \"$@\"; do [ \"$id\" = \"$b\" ] && keep=1; done; [ $keep = 1 ] || rm -f \"$f\"; done",
                    "_", root.thumbDir].concat(ids);
                thumbs.running = true;
            }
        }
    }
}
