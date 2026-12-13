import QtQuick
import QtQuick.Layouts
import qs
import qs.services

// Campo de búsqueda con lupa. Emite `navigate(delta)` con ↑/↓ y `accepted()` con Enter.
Rectangle {
    id: root

    property alias text: input.text
    property string placeholder: "Buscar..."
    property alias input: input

    signal navigate(int delta)
    signal accepted
    signal deleteRequested

    implicitHeight: 40
    radius: Theme.radiusPanelSm
    color: Theme.inputFill
    border.width: 1
    border.color: input.activeFocus ? Theme.accent : Theme.hairline

    function focusInput() { input.forceActiveFocus(); }

    RowLayout {
        anchors { fill: parent; leftMargin: Theme.gutterMd; rightMargin: Theme.gutterMd }
        spacing: Theme.gutterSm
        Icon { glyph: String.fromCodePoint(0xf002); color: Theme.dim }
        TextInput {
            id: input
            Layout.fillWidth: true
            color: Theme.fgInput
            font.family: Theme.fontText
            font.pixelSize: Theme.sizeBody
            selectionColor: Theme.selectionBg
            clip: true
            Keys.onPressed: event => {
                if (event.key === Qt.Key_Down || (event.key === Qt.Key_N && (event.modifiers & Qt.ControlModifier))) { root.navigate(1); event.accepted = true; }
                else if (event.key === Qt.Key_Up || (event.key === Qt.Key_P && (event.modifiers & Qt.ControlModifier))) { root.navigate(-1); event.accepted = true; }
                else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) { root.accepted(); event.accepted = true; }
                else if (event.key === Qt.Key_Delete && (event.modifiers & Qt.ShiftModifier)) { root.deleteRequested(); event.accepted = true; }
                else if (event.key === Qt.Key_Escape) { Panels.close(); event.accepted = true; }
            }
            Label {
                visible: !input.text
                anchors.verticalCenter: parent.verticalCenter
                text: root.placeholder
                color: Theme.dim
            }
        }
    }
}
