import QtQuick
import QtQuick.Layouts
import Quickshell
import qs
import qs.components
import qs.services

// Menú de energía: ↑↓ navegan, Enter ejecuta, Esc cierra.
// Reiniciar y Apagar piden un segundo Enter (o segundo clic) para confirmar.
Overlay {
    id: root
    name: "power"

    property int selected: 0
    property int confirming: -1   // índice de la fila esperando confirmación

    readonly property var items: [
        { icon: 0xf033e, text: "Bloquear", critical: false, confirm: false, cmd: ["sh", "-c", "pidof hyprlock || exec hyprlock"] },
        { icon: 0xf04b2, text: "Suspender", critical: false, confirm: false, cmd: ["systemctl", "suspend"] },
        { icon: 0xf0343, text: "Cerrar sesión", critical: false, confirm: false, cmd: ["hyprctl", "dispatch", "hl.dsp.exit()"] },
        { icon: 0xf0709, text: "Reiniciar", critical: true, confirm: true, cmd: ["systemctl", "reboot"] },
        { icon: 0xf0425, text: "Apagar", critical: true, confirm: true, cmd: ["systemctl", "poweroff"] }
    ]

    function activate(i) {
        const it = items[i];
        if (it.confirm && confirming !== i) {
            confirming = i;
            selected = i;
            return;
        }
        // el panel se destruye al cerrar: primero se lanza el proceso (con el retraso dentro de él,
        // para que el panel desaparezca antes de bloquear/suspender) y después se cierra
        Quickshell.execDetached(["sh", "-c", "sleep 0.25; exec \"$@\"", "_"].concat(it.cmd));
        Panels.close();
    }

    Component.onCompleted: panel.forceActiveFocus()

    function move(delta) {
        selected = (selected + delta + items.length) % items.length;
        confirming = -1;
    }

    GlassPanel {
        id: panel
        radius: Theme.radiusPanelSm
        width: 220
        height: col.implicitHeight + Theme.gutterSm * 2
        anchors.top: parent.top
        anchors.topMargin: Theme.barHeight + Theme.gutterSm
        anchors.right: parent.right
        anchors.rightMargin: Theme.edgeMargin

        focus: true
        Keys.onPressed: event => {
            if (event.key === Qt.Key_Down || event.key === Qt.Key_J) { root.move(1); event.accepted = true; }
            else if (event.key === Qt.Key_Up || event.key === Qt.Key_K) { root.move(-1); event.accepted = true; }
            else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) { root.activate(root.selected); event.accepted = true; }
        }

        // evita que un clic dentro del panel llegue al cierre por clic fuera
        MouseArea { anchors.fill: parent }

        ColumnLayout {
            id: col
            anchors { left: parent.left; right: parent.right; top: parent.top; margins: Theme.gutterSm }
            spacing: Theme.gutterXs

            ColumnLayout {
                Layout.fillWidth: true
                spacing: Theme.gutter2xs

                Repeater {
                    model: root.items
                    delegate: ListRow {
                        required property var modelData
                        required property int index
                        Layout.fillWidth: true
                        icon: String.fromCodePoint(modelData.icon)
                        text: (root.confirming === index) ? "Confirmar: " + modelData.text : modelData.text
                        critical: modelData.critical
                        selected: root.selected === index
                        textColor: (root.confirming === index) ? Theme.error : (selected ? Theme.fgSelected : Theme.fg)
                        onHovered: { root.selected = index; if (root.confirming !== index) root.confirming = -1; }
                        onClicked: root.activate(index)
                    }
                }
            }

            Rectangle {
                Layout.fillWidth: true
                Layout.topMargin: Theme.gutter2xs
                height: 1
                color: Theme.surface
            }

            Label {
                Layout.fillWidth: true
                Layout.bottomMargin: Theme.gutter2xs
                horizontalAlignment: Text.AlignHCenter
                variant: "hint"
                text: root.confirming >= 0 ? "Enter para confirmar · Esc cancelar" : "↑↓ · Enter · Esc"
            }
        }
    }
}
