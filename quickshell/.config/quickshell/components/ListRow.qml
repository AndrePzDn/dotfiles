import QtQuick
import QtQuick.Layouts
import qs

// Fila de lista: ícono + texto, con estado seleccionado y hover.
Rectangle {
    id: root

    property string icon: ""
    property string text: ""
    property bool selected: false
    property bool critical: false
    // el ícono toma el color de acento al seleccionar (salvo filas críticas)
    property color iconColor: critical ? Theme.error : (selected ? Theme.accent : Theme.fg)
    property color textColor: selected ? Theme.fgSelected : Theme.fg

    signal clicked
    signal hovered

    implicitHeight: 28
    radius: Theme.radiusRow
    color: selected ? Theme.selectedRow : (mouse.containsMouse ? Theme.surface : "transparent")

    Behavior on color { ColorAnimation { duration: Theme.durState; easing.type: Easing.OutQuad } }

    // resalte interior superior de 1px en la fila seleccionada
    Rectangle {
        visible: root.selected
        anchors { top: parent.top; left: parent.left; right: parent.right }
        anchors.leftMargin: root.radius / 2
        anchors.rightMargin: root.radius / 2
        height: 1
        color: Theme.selectedHighlight
    }

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: Theme.gutterMd
        anchors.rightMargin: Theme.gutterMd
        spacing: Theme.gutterSm

        Icon {
            glyph: root.icon
            color: root.iconColor
        }
        Label {
            Layout.fillWidth: true
            text: root.text
            color: root.textColor
            variant: root.selected ? "bodyMedium" : "body"
        }
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onEntered: root.hovered()
        onClicked: root.clicked()
    }
}
