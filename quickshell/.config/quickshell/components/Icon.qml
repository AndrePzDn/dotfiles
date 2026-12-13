import QtQuick
import qs

// Glifo Nerd Font monocromo de 18px
Text {
    property alias glyph: root.text
    id: root
    color: Theme.fg
    font.family: Theme.fontIcon
    font.pixelSize: Theme.iconSize
    width: Theme.iconSize
    height: Theme.iconSize
    horizontalAlignment: Text.AlignHCenter
    verticalAlignment: Text.AlignVCenter
    renderType: Text.NativeRendering
}
