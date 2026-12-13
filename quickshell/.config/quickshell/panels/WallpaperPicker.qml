import QtQuick
import QtQuick.Layouts
import Quickshell
import qs
import qs.components
import qs.services

// Selector de fondos: rejilla 4 columnas, búsqueda, Aleatorio. Flechas navegan, Enter aplica.
Overlay {
    id: root
    name: "wallpapers"

    property string query: ""
    property int selected: 0

    // lista filtrada [{name, path}]
    readonly property var entries: {
        const out = [];
        const m = Wallpapers.model;
        for (let i = 0; i < m.count; i++) {
            const n = m.get(i, "fileName");
            if (root.query === "" || n.toLowerCase().includes(root.query.toLowerCase()))
                out.push({ name: n, path: m.get(i, "filePath") });
        }
        return out;
    }

    Component.onCompleted: {
        Wallpapers.refresh();
        search.forceActiveFocus();
    }

    function applySelected() {
        if (entries[selected]) Wallpapers.apply(entries[selected].path);
    }
    function randomPick() {
        Wallpapers.random(entries.map(e => e.path));
    }
    function nav(d) {
        if (entries.length === 0) return;
        selected = Math.max(0, Math.min(entries.length - 1, selected + d));
        grid.positionViewAtIndex(selected, GridView.Contain);
    }

    GlassPanel {
        width: 900
        height: content.implicitHeight + Theme.gutterXl * 2
        anchors.centerIn: parent
        radius: Theme.radiusPanelLg

        MouseArea { anchors.fill: parent }

        ColumnLayout {
            id: content
            anchors { fill: parent; margins: Theme.gutterXl }
            spacing: Theme.gutterLg

            RowLayout {
                Layout.fillWidth: true
                spacing: Theme.gutterMd

                Rectangle {
                    Layout.fillWidth: true
                    height: 40
                    radius: Theme.radiusPanelSm
                    color: Theme.inputFill
                    border.width: 1
                    border.color: search.activeFocus ? Theme.accent : Theme.hairline

                    RowLayout {
                        anchors { fill: parent; leftMargin: Theme.gutterMd; rightMargin: Theme.gutterMd }
                        spacing: Theme.gutterSm
                        Icon { glyph: String.fromCodePoint(0xf002); color: Theme.dim }
                        TextInput {
                            id: search
                            Layout.fillWidth: true
                            color: Theme.fgInput
                            font.family: Theme.fontText
                            font.pixelSize: Theme.sizeBody
                            selectionColor: Theme.selectionBg
                            clip: true
                            onTextChanged: { root.query = text; root.selected = 0; }
                            Keys.onPressed: event => {
                                if (event.key === Qt.Key_Right) { root.nav(1); event.accepted = true; }
                                else if (event.key === Qt.Key_Left) { root.nav(-1); event.accepted = true; }
                                else if (event.key === Qt.Key_Down) { root.nav(4); event.accepted = true; }
                                else if (event.key === Qt.Key_Up) { root.nav(-4); event.accepted = true; }
                                else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) { root.applySelected(); event.accepted = true; }
                                else if (event.key === Qt.Key_Escape) { Panels.close(); event.accepted = true; }
                            }
                            Label {
                                visible: !search.text
                                anchors.verticalCenter: parent.verticalCenter
                                text: "Buscar fondo de pantalla..."
                                color: Theme.dim
                            }
                        }
                    }
                }

                Rectangle {
                    height: 40
                    width: randomRow.implicitWidth + Theme.gutterMd * 2
                    radius: Theme.radiusPanelSm
                    color: randomMouse.containsMouse ? Theme.surface : Qt.rgba(1, 1, 1, 0.04)
                    RowLayout {
                        id: randomRow
                        anchors.centerIn: parent
                        spacing: Theme.gutterSm
                        Icon { glyph: String.fromCodePoint(0xf049d); color: Theme.accent }
                        Label { text: "Aleatorio"; variant: "bodyMedium" }
                    }
                    MouseArea {
                        id: randomMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.randomPick()
                    }
                }
            }

            GridView {
                id: grid
                Layout.fillWidth: true
                Layout.preferredHeight: Math.max(1, Math.min(3, Math.ceil(root.entries.length / 4))) * cellHeight
                interactive: true
                boundsBehavior: Flickable.StopAtBounds
                clip: true
                cellWidth: width / 4
                cellHeight: cellWidth * 9 / 16 + 30
                model: root.entries

                delegate: Item {
                    id: card
                    required property var modelData
                    required property int index
                    readonly property bool isSel: root.selected === index
                    readonly property bool isCurrent: Wallpapers.current === modelData.path
                    width: grid.cellWidth
                    height: grid.cellHeight

                    Rectangle {
                        id: thumb
                        x: Theme.gutterSm / 2; y: 0
                        width: parent.width - Theme.gutterSm
                        height: width * 9 / 16
                        radius: Theme.radiusRow
                        color: Theme.surface
                        border.width: card.isSel ? 2 : 1
                        border.color: card.isSel ? Theme.accent : Theme.surface
                        clip: true

                        Image {
                            anchors.fill: parent
                            anchors.margins: 2
                            source: "file://" + card.modelData.path
                            sourceSize.width: 400
                            sourceSize.height: 225
                            fillMode: Image.PreserveAspectCrop
                            asynchronous: true
                            cache: true
                        }
                        Rectangle {
                            visible: card.isCurrent
                            anchors { right: parent.right; top: parent.top; margins: Theme.gutterSm }
                            width: 22; height: 22; radius: 11
                            color: Theme.bg
                            Icon { anchors.centerIn: parent; glyph: String.fromCodePoint(0xf012c); color: Theme.success; font.pixelSize: 14; width: 14; height: 14 }
                        }
                    }
                    Label {
                        anchors { top: thumb.bottom; topMargin: Theme.gutterXs; left: thumb.left; right: thumb.right }
                        text: card.modelData.name
                        variant: card.isSel ? "labelMedium" : "label"
                        color: card.isSel ? Theme.fgSelected : Theme.fg
                    }
                    MouseArea {
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onEntered: root.selected = card.index
                        onClicked: { root.selected = card.index; root.applySelected(); }
                    }
                }
            }

            Label {
                visible: root.entries.length === 0
                Layout.alignment: Qt.AlignHCenter
                text: "Sin fondos en ~/Pictures/Wallpaper"
                color: Theme.dim
            }

            Rectangle { Layout.fillWidth: true; height: 1; color: Theme.surface }

            RowLayout {
                Layout.fillWidth: true
                Icon { glyph: String.fromCodePoint(0xf0e09); color: Theme.accent }
                Label {
                    Layout.fillWidth: true
                    variant: "label"
                    color: Theme.fgSecondary
                    text: "Actual: " + (Wallpapers.current.split("/").pop() || "—") + (Wallpapers.resolution ? " · " + Wallpapers.resolution : "")
                }
                Label { variant: "hint"; text: "↑↓←→ navegar · Enter aplicar · Esc cerrar" }
            }
        }
    }
}
