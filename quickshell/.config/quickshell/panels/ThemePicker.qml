import QtQuick
import QtQuick.Layouts
import Quickshell
import qs
import qs.components
import qs.services

// Selector de temas: lista con muestras de color + vista previa de terminal. ↑↓ navegan, Enter aplica.
Overlay {
    id: root
    name: "themes"

    property int selected: 0
    readonly property var themes: Themes.themes
    readonly property var preview: themes[selected] ?? null

    function syncSelection() {
        const i = themes.findIndex(t => t.id === Themes.current);
        if (i >= 0) selected = i;
    }
    onThemesChanged: syncSelection()
    Component.onCompleted: { Themes.refresh(); syncSelection(); panel.forceActiveFocus(); }

    function move(d) {
        if (themes.length) selected = (selected + d + themes.length) % themes.length;
    }
    function applySelected() {
        if (preview) Themes.apply(preview.id);
    }

    GlassPanel {
        id: panel
        width: 600
        height: 440
        anchors.centerIn: parent
        radius: Theme.radiusPanelLg

        focus: true
        Keys.onPressed: event => {
            if (event.key === Qt.Key_Down || event.key === Qt.Key_J) { root.move(1); event.accepted = true; }
            else if (event.key === Qt.Key_Up || event.key === Qt.Key_K) { root.move(-1); event.accepted = true; }
            else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) { root.applySelected(); event.accepted = true; }
        }

        MouseArea { anchors.fill: parent }

        ColumnLayout {
            anchors { fill: parent; margins: Theme.gutterLg }
            spacing: Theme.gutterLg

            RowLayout {
                Layout.fillWidth: true
                Icon { glyph: String.fromCodePoint(0xf03d8); color: Theme.accent }
                Label { Layout.fillWidth: true; text: "Selector de temas"; variant: "title" }
                Label { variant: "hint"; text: root.themes.length + " temas disponibles" }
            }
            Rectangle { Layout.fillWidth: true; height: 1; color: Theme.surface }

            RowLayout {
                Layout.fillWidth: true
                Layout.fillHeight: true
                spacing: Theme.gutterLg

                // Lista
                ColumnLayout {
                    Layout.preferredWidth: 1
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    spacing: Theme.gutterXs

                    Repeater {
                        model: root.themes
                        delegate: Rectangle {
                            id: row
                            required property var modelData
                            required property int index
                            readonly property bool sel: root.selected === index
                            Layout.fillWidth: true
                            implicitHeight: 52
                            radius: Theme.radiusRow
                            color: sel ? Theme.selectedRow : (rowMouse.containsMouse ? Theme.surface : "transparent")
                            Behavior on color { ColorAnimation { duration: Theme.durState } }

                            RowLayout {
                                anchors { fill: parent; leftMargin: Theme.gutterMd; rightMargin: Theme.gutterMd }
                                ColumnLayout {
                                    Layout.fillWidth: true
                                    spacing: Theme.gutterXs
                                    Label {
                                        Layout.fillWidth: true
                                        text: row.modelData.name
                                        variant: row.sel ? "bodyMedium" : "body"
                                        color: row.sel ? Theme.fgSelected : Theme.fg
                                    }
                                    Row {
                                        spacing: Theme.gutterXs
                                        Repeater {
                                            model: ["bg", "fg", "accent", "success", "warning", "error"]
                                            delegate: Rectangle {
                                                required property string modelData
                                                width: 12; height: 12; radius: Theme.radiusSm
                                                color: row.modelData.colors[modelData]
                                                border.width: modelData === "bg" ? 1 : 0
                                                border.color: Theme.surface
                                            }
                                        }
                                    }
                                }
                                Icon {
                                    visible: Themes.current === row.modelData.id
                                    glyph: String.fromCodePoint(0xf012c)
                                    color: Theme.accent
                                }
                            }
                            MouseArea {
                                id: rowMouse
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onEntered: root.selected = row.index
                                onClicked: { root.selected = row.index; root.applySelected(); }
                            }
                        }
                    }
                    Item { Layout.fillHeight: true }
                }

                // Vista previa de terminal con los colores del tema resaltado
                Rectangle {
                    id: term
                    Layout.preferredWidth: 1
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    radius: Theme.radiusRowLg
                    readonly property var c: root.preview ? root.preview.colors : Theme.fallbackColors
                    color: c.bg ?? Theme.bg
                    border.width: 1
                    border.color: Theme.surface

                    ColumnLayout {
                        anchors { fill: parent; margins: Theme.gutterMd }
                        spacing: Theme.gutterSm

                        RowLayout {
                            Layout.fillWidth: true
                            Label {
                                Layout.fillWidth: true
                                text: "kitty — " + (root.preview ? root.preview.name : "")
                                variant: "label"
                                color: term.c.fgSecondary ?? Theme.fg
                            }
                            Repeater {
                                model: ["success", "warning", "error"]
                                delegate: Rectangle {
                                    required property string modelData
                                    width: 10; height: 10; radius: 5
                                    color: term.c[modelData] ?? "gray"
                                }
                            }
                        }
                        Rectangle { Layout.fillWidth: true; height: 1; color: term.c.surface ?? Theme.surface }

                        component Mono: Text {
                            font.family: "JetBrains Mono, SFMono Nerd Font, monospace"
                            font.pixelSize: 12
                            color: term.c.fg ?? Theme.fg
                            textFormat: Text.RichText
                            renderType: Text.NativeRendering
                        }
                        Mono {
                            text: "<font color='" + term.c.accent + "'>~/hypr</font> <font color='" + term.c.success + "'>main</font> $ nvim hyprland.lua"
                        }
                        Mono { text: "<font color='" + term.c.warning + "'>general</font> {" }
                        Mono { text: "&nbsp;&nbsp;<font color='" + term.c.accent + "'>gaps_in</font> = 6" }
                        Mono { text: "&nbsp;&nbsp;<font color='" + term.c.accent + "'>gaps_out</font> = 12" }
                        Mono { text: "&nbsp;&nbsp;<font color='" + term.c.error + "'>border_size</font> = 0" }
                        Mono { text: "}" }
                        Mono { text: "<font color='" + term.c.dim + "'># comentario</font>" }
                        Item { Layout.fillHeight: true }
                    }
                }
            }

            RowLayout {
                Layout.fillWidth: true
                Label { Layout.fillWidth: true; variant: "hint"; text: "Aplica a todo el sistema" }
                Label { variant: "hint"; text: "↑↓ navegar · Enter aplicar · Esc cerrar" }
            }
        }
    }
}
