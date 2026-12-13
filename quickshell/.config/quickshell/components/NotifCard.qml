import QtQuick
import QtQuick.Layouts
import qs
import qs.services

// Tarjeta de notificación (centro y toasts comparten el estilo).
// item: {uid, appName, summary, body, urgency, time, image}
Rectangle {
    id: root

    property var item
    property bool selected: false
    property bool showClose: true
    property bool showActions: true
    readonly property var notif: Notifs.live[item.uid] ?? null
    readonly property bool critical: item.urgency === 2

    signal closeRequested

    implicitHeight: col.implicitHeight + Theme.gutterMd * 2
    radius: Theme.radiusRowLg
    color: selected ? Theme.selectedRow : (hover.hovered ? Theme.surface : Qt.rgba(1, 1, 1, 0.04))
    Behavior on color { ColorAnimation { duration: Theme.durState } }

    // borde izquierdo de las críticas
    Rectangle {
        visible: root.critical
        width: 3; radius: 1.5
        anchors { left: parent.left; top: parent.top; bottom: parent.bottom; margins: 8 }
        color: Theme.error
    }

    HoverHandler { id: hover }

    RowLayout {
        id: col
        anchors { left: parent.left; right: parent.right; top: parent.top; margins: Theme.gutterMd }
        anchors.leftMargin: Theme.gutterMd + (root.critical ? 6 : 0)
        spacing: Theme.gutterMd

        Rectangle {
            visible: root.item.image !== ""
            Layout.alignment: Qt.AlignTop
            width: 36; height: 36; radius: Theme.radiusRow
            color: Theme.surface
            clip: true
            Image {
                anchors.fill: parent
                source: root.item.image
                fillMode: Image.PreserveAspectCrop
                asynchronous: true
            }
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: Theme.gutterXs

            RowLayout {
                Layout.fillWidth: true
                Label {
                    Layout.fillWidth: true
                    text: root.item.summary
                    variant: "title"
                    color: root.critical ? Theme.error : Theme.fgSecondary
                }
                Label { text: Notifs.timeAgo(root.item.time); variant: "hint"; Layout.alignment: Qt.AlignTop; font.features: { "tnum": 1 } }
                Item {
                    visible: root.showClose
                    width: 18; height: 18
                    opacity: hover.hovered ? 1 : 0
                    Behavior on opacity { NumberAnimation { duration: Theme.durState } }
                    Icon { anchors.centerIn: parent; glyph: String.fromCodePoint(0xf0156); color: closeMouse.containsMouse ? Theme.fg : Theme.dim; font.pixelSize: 14; width: 14; height: 14 }
                    MouseArea { id: closeMouse; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: root.closeRequested() }
                }
            }
            Label {
                visible: root.item.body !== ""
                Layout.fillWidth: true
                text: root.item.body
                color: Theme.fg
                wrapMode: Text.Wrap
                maximumLineCount: 3
                elide: Text.ElideRight
                textFormat: Text.StyledText
            }
            RowLayout {
                visible: root.showActions && root.notif && root.notif.actions.length > 0
                spacing: Theme.gutterSm
                Repeater {
                    model: root.notif ? root.notif.actions : []
                    delegate: Rectangle {
                        required property var modelData
                        required property int index
                        implicitWidth: actLabel.implicitWidth + Theme.gutterMd * 2
                        implicitHeight: 26
                        radius: Theme.radiusRow
                        color: index === 0 ? Theme.accent : Theme.surface
                        Label { id: actLabel; anchors.centerIn: parent; text: modelData.text; variant: "labelMedium"; color: index === 0 ? Theme.bg : Theme.fg }
                        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: modelData.invoke() }
                    }
                }
            }
        }
    }
}
