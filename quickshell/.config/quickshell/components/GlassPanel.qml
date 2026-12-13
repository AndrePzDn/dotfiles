import QtQuick
import QtQuick.Effects
import qs

// Panel de vidrio oscuro: degradado, borde de 1px y sombra suave.
Item {
    id: root

    property int radius: Theme.radiusPanelLg
    default property alias content: inner.data

    Rectangle {
        id: shadowSource
        anchors.fill: parent
        radius: root.radius
        color: "black"
        visible: false
        layer.enabled: true
    }

    MultiEffect {
        anchors.fill: shadowSource
        source: shadowSource
        shadowEnabled: true
        shadowColor: Qt.rgba(0, 0, 0, 0.45)
        shadowBlur: 1.0
        shadowVerticalOffset: 12
        shadowScale: 1.0
        autoPaddingEnabled: true
    }

    Rectangle {
        anchors.fill: parent
        radius: root.radius
        border.width: 1
        border.color: Theme.hairline
        gradient: Gradient {
            GradientStop { position: 0.0; color: Theme.panelTop }
            GradientStop { position: 1.0; color: Theme.panelBottom }
        }
    }

    Item {
        id: inner
        anchors.fill: parent
    }
}
