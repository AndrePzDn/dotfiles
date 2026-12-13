import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import qs
import qs.components
import Quickshell.Services.Notifications
import qs.services

// Toasts arriba a la derecha. La barra de progreso se pausa con el mouse;
// las críticas no se descartan solas.
PanelWindow {
    id: root

    anchors { top: true; right: true }
    margins { top: Theme.barHeight + Theme.gutterSm; right: Theme.edgeMargin }
    implicitWidth: 340
    implicitHeight: Math.max(1, stack.implicitHeight)
    exclusionMode: ExclusionMode.Ignore
    color: "transparent"
    visible: Notifs.toasts.length > 0

    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "qs-toasts"
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None

    // solo las tarjetas reciben el mouse
    mask: Region { item: stack }

    ColumnLayout {
        id: stack
        width: parent.width
        spacing: Theme.gutterSm

        Repeater {
            // ScriptModel compara por identidad: al quitar un toast los demás conservan su temporizador
            model: ScriptModel { values: Notifs.toasts }
            delegate: GlassPanel {
                id: toast
                required property var modelData     // Notification
                readonly property var entry: Notifs.items.find(i => Notifs.uidOf[modelData.id] === i.uid) ?? null
                readonly property bool critical: modelData.urgency === NotificationUrgency.Critical
                readonly property int lifetime: modelData.expireTimeout > 0 ? modelData.expireTimeout * 1000 : 5000
                property real elapsed: 0

                Layout.fillWidth: true
                implicitHeight: Math.max(84, card.implicitHeight)
                radius: Theme.radiusPanelSm
                visible: entry !== null

                // entrada
                opacity: 0
                Component.onCompleted: opacity = 1
                Behavior on opacity { NumberAnimation { duration: Theme.durEnter; easing.type: Easing.OutCubic } }

                NotifCard {
                    id: card
                    anchors.fill: parent
                    item: toast.entry ?? ({ uid: "", summary: "", body: "", urgency: 1, time: 0, image: "" })
                    showActions: true
                    color: "transparent"
                    onCloseRequested: Notifs.hideToast(toast.modelData)
                }

                MouseArea {
                    id: hoverArea
                    anchors.fill: parent
                    hoverEnabled: true
                    acceptedButtons: Qt.NoButton
                }

                Timer {
                    interval: 50
                    repeat: true
                    running: !toast.critical && !hoverArea.containsMouse
                    onTriggered: {
                        toast.elapsed += 50;
                        if (toast.elapsed >= toast.lifetime) Notifs.hideToast(toast.modelData);
                    }
                }

                // progreso
                Rectangle {
                    visible: !toast.critical
                    anchors { left: parent.left; bottom: parent.bottom; leftMargin: Theme.radiusPanelSm; bottomMargin: 2 }
                    height: 2; radius: 1
                    width: (parent.width - Theme.radiusPanelSm * 2) * Math.min(1, toast.elapsed / toast.lifetime)
                    color: Theme.accent
                    opacity: 0.8
                }
            }
        }
    }
}
