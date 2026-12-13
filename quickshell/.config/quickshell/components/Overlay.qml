import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland
import qs
import qs.services

// Ventana de capa a pantalla completa, transparente: captura el teclado, cierra con Esc
// y con clic fuera del panel. El contenido se posiciona dentro con anclas normales.
PanelWindow {
    id: root

    property string name: "panel"
    // salida del panel
    property bool closing: false
    default property alias content: area.data

    screen: Quickshell.screens.find(s => s.name === Hyprland.focusedMonitor?.name) ?? Quickshell.screens[0]
    anchors { top: true; bottom: true; left: true; right: true }
    exclusionMode: ExclusionMode.Ignore
    color: "transparent"

    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "qs-" + root.name
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

    // clic fuera del panel
    MouseArea {
        anchors.fill: parent
        onClicked: Panels.close()
    }

    Item {
        id: area
        anchors.fill: parent
        focus: true
        Keys.onEscapePressed: Panels.close()
    }
}
