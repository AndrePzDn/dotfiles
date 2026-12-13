import QtQuick
import qs

// Interruptor 36×20 (como en el diseño)
Item {
    id: root
    property bool checked: false
    signal toggled(bool value)

    implicitWidth: 36
    implicitHeight: 20

    Rectangle {
        anchors.fill: parent
        radius: height / 2
        color: root.checked ? Theme.accent : Theme.surface
        Behavior on color { ColorAnimation { duration: Theme.durState } }

        Rectangle {
            width: 14; height: 14; radius: 7
            anchors.verticalCenter: parent.verticalCenter
            x: root.checked ? parent.width - width - 3 : 3
            color: root.checked ? Theme.bg : Theme.fg
            Behavior on x { NumberAnimation { duration: Theme.durState; easing.type: Easing.OutQuad } }
        }
    }
    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: root.toggled(!root.checked)
    }
}
