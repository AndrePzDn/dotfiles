import QtQuick
import QtQuick.Layouts
import Quickshell
import qs
import qs.components
import qs.services

// Lanzador de aplicaciones. Escribe para filtrar, ↑↓ navegan, Enter abre, Esc cierra.
Overlay {
    id: root
    name: "launcher"

    property string query: ""
    property int selected: 0

    // puntaje de coincidencia difusa: mayor es mejor, -1 si no coincide
    function score(entry, q) {
        if (q === "") return 0;
        const hay = [entry.name, entry.genericName, entry.keywords ? entry.keywords.join(" ") : "", entry.comment]
            .join(" ").toLowerCase();
        const name = entry.name.toLowerCase();
        if (name.startsWith(q)) return 100;
        if (name.includes(q)) return 80;
        if (hay.includes(q)) return 50;
        // subsecuencia en el nombre (ej. "ffx" -> firefox)
        let i = 0;
        for (const ch of name) if (ch === q[i]) i++;
        return i === q.length ? 20 : -1;
    }

    readonly property var results: {
        const q = query.trim().toLowerCase();
        const out = [];
        for (const e of DesktopEntries.applications.values) {
            if (e.noDisplay) continue;
            const s = score(e, q);
            if (s >= 0) out.push({ e: e, s: s });
        }
        out.sort((a, b) => (b.s - a.s) || a.e.name.localeCompare(b.e.name));
        return out.map(x => x.e);
    }

    function launch(entry) {
        if (!entry) return;
        Panels.close();
        entry.execute();
    }
    function move(d) {
        if (results.length === 0) return;
        selected = Math.max(0, Math.min(results.length - 1, selected + d));
        listView.positionViewAtIndex(selected, ListView.Contain);
    }

    Component.onCompleted: search.focusInput()

    GlassPanel {
        id: panel
        width: 560
        height: 56 + 40 + Theme.gutterMd + Math.min(8, Math.max(1, root.results.length)) * 40 + Theme.gutterLg * 2 - 56 + 30
        anchors.horizontalCenter: parent.horizontalCenter
        y: parent.height * 0.18
        radius: Theme.radiusPanelLg
        Behavior on height { NumberAnimation { duration: Theme.durState } }

        MouseArea { anchors.fill: parent }

        ColumnLayout {
            anchors { fill: parent; margins: Theme.gutterLg }
            spacing: Theme.gutterMd

            SearchField {
                id: search
                Layout.fillWidth: true
                placeholder: "Buscar aplicación..."
                onTextChanged: { root.query = text; root.selected = 0; }
                onNavigate: d => root.move(d)
                onAccepted: root.launch(root.results[root.selected])
            }

            ListView {
                id: listView
                Layout.fillWidth: true
                Layout.fillHeight: true
                clip: true
                model: root.results
                boundsBehavior: Flickable.StopAtBounds
                spacing: 0

                delegate: Rectangle {
                    id: row
                    required property var modelData
                    required property int index
                    readonly property bool sel: root.selected === index
                    readonly property string iconPath: modelData.icon ? (Quickshell.iconPath(modelData.icon, true) || "") : ""
                    width: listView.width
                    height: 40
                    radius: Theme.radiusRow
                    color: sel ? Theme.selectedRow : (rowMouse.containsMouse ? Theme.surface : "transparent")
                    Behavior on color { ColorAnimation { duration: Theme.durState } }

                    RowLayout {
                        anchors { fill: parent; leftMargin: Theme.gutterMd; rightMargin: Theme.gutterMd }
                        spacing: Theme.gutterMd
                        Item {
                            width: 24; height: 24
                            Image {
                                anchors.fill: parent
                                visible: row.iconPath !== ""
                                source: row.iconPath.startsWith("/") ? "file://" + row.iconPath : row.iconPath
                                sourceSize.width: 48; sourceSize.height: 48
                                asynchronous: true
                                fillMode: Image.PreserveAspectFit
                            }
                            Icon { anchors.centerIn: parent; visible: row.iconPath === ""; glyph: String.fromCodePoint(0xf0b2f); color: Theme.dim }
                        }
                        Label {
                            Layout.fillWidth: true
                            text: row.modelData.name
                            variant: row.sel ? "bodyMedium" : "body"
                            color: row.sel ? Theme.fgSelected : Theme.fg
                        }
                        Label {
                            visible: row.sel && row.modelData.genericName !== ""
                            text: row.modelData.genericName
                            variant: "hint"
                        }
                    }
                    MouseArea {
                        id: rowMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onEntered: root.selected = row.index
                        onClicked: root.launch(row.modelData)
                    }
                }

                Label {
                    visible: root.results.length === 0
                    anchors.centerIn: parent
                    text: "Sin resultados"
                    color: Theme.dim
                }
            }

            Label { Layout.alignment: Qt.AlignRight; variant: "hint"; text: "↑↓ navegar · Enter abrir · Esc cerrar" }
        }
    }
}
