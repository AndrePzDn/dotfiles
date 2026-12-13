import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import qs
import qs.components
import qs.services

// Historial del portapapeles junto al cursor. Escribe para filtrar, Enter copia,
// Shift+Supr borra la entrada, Esc cierra.
Overlay {
    id: root
    name: "clipboard"

    readonly property int panelW: 420
    readonly property int panelH: 340
    readonly property int gap: 4

    property string query: ""
    property int selected: 0
    // posición del cursor en coordenadas del monitor
    property real cx: width / 2
    property real cy: height / 2

    readonly property var results: {
        const q = query.trim().toLowerCase();
        return q === "" ? Clipboard.entries : Clipboard.entries.filter(e => e.text.toLowerCase().includes(q));
    }

    function move(d) {
        if (results.length === 0) return;
        selected = Math.max(0, Math.min(results.length - 1, selected + d));
        listView.positionViewAtIndex(selected, ListView.Contain);
    }
    function pick(entry) {
        if (!entry) return;
        Clipboard.copy(entry);
        Panels.close();
    }
    function removeSelected() {
        const e = results[selected];
        if (e) {
            Clipboard.remove(e);
            selected = Math.max(0, Math.min(selected, results.length - 2));
        }
    }

    Component.onCompleted: {
        Clipboard.refresh();
        cursor.running = true;
        search.focusInput();
    }

    // posición del cursor (hyprctl cursorpos -> "x, y")
    Process {
        id: cursor
        command: ["hyprctl", "cursorpos"]
        stdout: StdioCollector {
            onStreamFinished: {
                const m = text.match(/(-?\d+),\s*(-?\d+)/);
                if (m) {
                    root.cx = parseInt(m[1]) - (root.screen ? root.screen.x : 0);
                    root.cy = parseInt(m[2]) - (root.screen ? root.screen.y : 0);
                }
            }
        }
    }

    GlassPanel {
        id: panel
        width: root.panelW
        height: root.panelH
        radius: Theme.radiusPanelSm

        // se ancla a la esquina más cercana al cursor para no salirse de la pantalla
        readonly property bool nearRight: root.cx > root.width / 2
        readonly property bool nearTop: root.cy < root.height / 2
        x: Math.max(Theme.edgeMargin, Math.min(root.width - width - Theme.edgeMargin, nearRight ? root.cx - width - root.gap : root.cx + root.gap))
        y: Math.max(Theme.edgeMargin, Math.min(root.height - height - Theme.edgeMargin, nearTop ? root.cy + root.gap : root.cy - height - root.gap))

        MouseArea { anchors.fill: parent }

        ColumnLayout {
            anchors { fill: parent; margins: Theme.gutterSm }
            spacing: Theme.gutterSm

            SearchField {
                id: search
                Layout.fillWidth: true
                implicitHeight: 34
                placeholder: "Buscar en el portapapeles..."
                onTextChanged: { root.query = text; root.selected = 0; }
                onNavigate: d => root.move(d)
                onAccepted: root.pick(root.results[root.selected])
                onDeleteRequested: root.removeSelected()
            }

            ListView {
                id: listView
                Layout.fillWidth: true
                Layout.fillHeight: true
                clip: true
                model: root.results
                boundsBehavior: Flickable.StopAtBounds

                delegate: Rectangle {
                    id: row
                    required property var modelData
                    required property int index
                    readonly property bool sel: root.selected === index
                    width: listView.width
                    readonly property bool hasThumb: modelData.thumb !== "" && Clipboard.thumbsReady > 0
                    height: hasThumb ? 64 : 30
                    radius: Theme.radiusRow
                    color: sel ? Theme.selectedRow : (rowMouse.containsMouse ? Theme.surface : "transparent")
                    Behavior on color { ColorAnimation { duration: Theme.durState } }

                    RowLayout {
                        anchors { fill: parent; leftMargin: Theme.gutterSm; rightMargin: Theme.gutterSm }
                        spacing: Theme.gutterSm
                        Icon {
                            visible: !row.hasThumb
                            glyph: String.fromCodePoint(row.modelData.image ? 0xf02e9 : 0xf018f)
                            color: row.sel ? Theme.accent : Theme.dim
                        }
                        Rectangle {
                            visible: row.hasThumb
                            width: 72; height: 52; radius: Theme.radiusRow
                            color: Theme.surface
                            clip: true
                            Image {
                                anchors.fill: parent
                                source: row.hasThumb ? row.modelData.thumb : ""
                                sourceSize.width: 144; sourceSize.height: 104
                                fillMode: Image.PreserveAspectCrop
                                asynchronous: true
                                cache: false
                            }
                        }
                        Label {
                            Layout.fillWidth: true
                            text: row.modelData.text
                            color: row.sel ? Theme.fgSelected : Theme.fg
                            variant: row.sel ? "bodyMedium" : "body"
                        }
                    }
                    MouseArea {
                        id: rowMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onEntered: root.selected = row.index
                        onClicked: root.pick(row.modelData)
                    }
                }

                Label {
                    visible: root.results.length === 0
                    anchors.centerIn: parent
                    text: Clipboard.entries.length === 0 ? "Portapapeles vacío" : "Sin resultados"
                    color: Theme.dim
                }
            }

            Label { Layout.alignment: Qt.AlignRight; variant: "hint"; text: "Enter copiar · Shift+Supr borrar · Esc cerrar" }
        }
    }
}
