import QtQuick
import QtQuick.Layouts
import Quickshell
import qs
import qs.components
import qs.services

// Centro de notificaciones. ↑↓ navegan, Supr descarta, Esc cierra.
Overlay {
    id: root
    name: "notifications"

    property int selected: 0
    readonly property var items: Notifs.items

    // agrupadas por app, conservando el orden de la más reciente de cada grupo
    readonly property var groups: {
        const order = [];
        const by = {};
        for (const it of items) {
            if (!by[it.appName]) { by[it.appName] = []; order.push(it.appName); }
            by[it.appName].push(it);
        }
        return order.map(a => ({ app: a, list: by[a] }));
    }
    // lista plana en orden visual (para la selección)
    readonly property var flat: groups.reduce((acc, g) => acc.concat(g.list), [])

    function move(d) { if (flat.length) selected = (selected + d + flat.length) % flat.length; }
    function dismissSelected() {
        const it = flat[selected];
        if (it) { Notifs.dismiss(it.uid); selected = Math.min(selected, flat.length - 2); if (selected < 0) selected = 0; }
    }
    function activateSelected() {
        const it = flat[selected];
        const n = it ? Notifs.live[it.uid] : null;
        if (n && n.actions.length > 0) { n.actions[0].invoke(); }
    }

    Component.onCompleted: panel.forceActiveFocus()

    GlassPanel {
        id: panel
        width: 380
        height: 720
        radius: Theme.radiusPanelLg
        anchors.top: parent.top
        anchors.topMargin: Theme.barHeight + Theme.gutterSm
        anchors.right: parent.right
        anchors.rightMargin: Theme.edgeMargin

        focus: true
        Keys.onPressed: event => {
            if (event.key === Qt.Key_Down || event.key === Qt.Key_J) { root.move(1); event.accepted = true; }
            else if (event.key === Qt.Key_Up || event.key === Qt.Key_K) { root.move(-1); event.accepted = true; }
            else if (event.key === Qt.Key_Delete || event.key === Qt.Key_Backspace) { root.dismissSelected(); event.accepted = true; }
            else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) { root.activateSelected(); event.accepted = true; }
        }

        MouseArea { anchors.fill: parent }

        ColumnLayout {
            anchors { fill: parent; margins: Theme.gutterLg }
            spacing: Theme.gutterMd

            RowLayout {
                Layout.fillWidth: true
                Label { Layout.fillWidth: true; text: "Notificaciones"; variant: "title" }
                Label { text: "No molestar"; variant: "label" }
                Toggle { checked: Notifs.dnd; onToggled: v => Notifs.setDnd(v) }
                Label {
                    text: "Limpiar todo"
                    variant: "label"
                    color: clearMouse.containsMouse ? Theme.fgSelected : Theme.accent
                    MouseArea { id: clearMouse; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: Notifs.clear() }
                }
            }
            Rectangle { Layout.fillWidth: true; height: 1; color: Theme.surface }

            Flickable {
                id: flick
                Layout.fillWidth: true
                Layout.fillHeight: true
                contentHeight: list.implicitHeight
                clip: true
                boundsBehavior: Flickable.StopAtBounds

                ColumnLayout {
                    id: list
                    width: flick.width
                    spacing: Theme.gutterSm

                    Repeater {
                        model: root.groups
                        delegate: ColumnLayout {
                            id: grp
                            required property var modelData
                            Layout.fillWidth: true
                            spacing: Theme.gutterXs
                            Label { text: grp.modelData.app; variant: "hint"; Layout.leftMargin: Theme.gutterXs }
                            Repeater {
                                model: grp.modelData.list
                                delegate: NotifCard {
                                    required property var modelData
                                    Layout.fillWidth: true
                                    item: modelData
                                    selected: root.flat[root.selected]?.uid === modelData.uid
                                    onCloseRequested: Notifs.dismiss(modelData.uid)
                                }
                            }
                        }
                    }

                    Label {
                        visible: root.items.length === 0
                        Layout.alignment: Qt.AlignHCenter
                        Layout.topMargin: 240
                        text: "Sin notificaciones"
                        color: Theme.dim
                    }
                }
            }

            RowLayout {
                Layout.fillWidth: true
                Item { Layout.fillWidth: true }
                Label { variant: "hint"; text: "↑↓ navegar · Supr descartar · Esc cerrar" }
            }
        }
    }
}
