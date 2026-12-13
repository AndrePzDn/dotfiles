import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Networking
import Quickshell.Bluetooth
import qs
import qs.components
import qs.services

// Wi-Fi y Bluetooth. Tab cambia de pestaña, ↑↓ navegan, Enter conecta/desconecta, Esc cierra.
Overlay {
    id: root
    name: "network"

    property int tab: Panels.tab       // 0 = Wi-Fi, 1 = Bluetooth
    property int selected: 0
    property string pskTarget: ""      // SSID esperando contraseña

    // ---------- Wi-Fi ----------
    readonly property var wifiDev: Networking.devices.values.find(d => d.type === DeviceType.Wifi) ?? null
    readonly property var nets: {
        if (!wifiDev) return [];
        const arr = wifiDev.networks.values.slice();
        arr.sort((a, b) => (b.connected - a.connected) || (b.signalStrength - a.signalStrength));
        return arr;
    }
    readonly property var activeNet: nets.find(n => n.connected) ?? null
    readonly property var otherNets: nets.filter(n => !n.connected)

    // ---------- Bluetooth ----------
    readonly property var adapter: Bluetooth.defaultAdapter
    readonly property var btDevices: {
        if (!adapter) return [];
        const arr = adapter.devices.values.filter(d => d.name && !/^([0-9A-Fa-f]{2}[-:]){5}[0-9A-Fa-f]{2}$/.test(d.name));
        arr.sort((a, b) => (b.connected - a.connected) || ((b.paired || b.bonded) - (a.paired || a.bonded)) || a.name.localeCompare(b.name));
        return arr;
    }
    readonly property var pairedDevs: btDevices.filter(d => d.paired || d.bonded)
    readonly property var nearbyDevs: btDevices.filter(d => !(d.paired || d.bonded))

    // filas navegables de la pestaña activa, en orden visual
    readonly property var rows: tab === 0 ? ((activeNet ? [activeNet] : []).concat(otherNets)) : pairedDevs.concat(nearbyDevs)

    function strengthGlyph(s) {
        const g = s > 0.8 ? 0xf0928 : s > 0.6 ? 0xf0925 : s > 0.4 ? 0xf0922 : s > 0.2 ? 0xf091f : 0xf092f;
        return String.fromCodePoint(g);
    }
    function btGlyph(icon) {
        if (icon.indexOf("headset") >= 0 || icon.indexOf("headphone") >= 0) return 0xf02cb;
        if (icon.indexOf("mouse") >= 0) return 0xf037d;
        if (icon.indexOf("keyboard") >= 0) return 0xf030c;
        if (icon.indexOf("phone") >= 0) return 0xf011c;
        if (icon.indexOf("audio") >= 0) return 0xf04c3;
        return 0xf00af;
    }
    function secured(n) { return n.security !== WifiSecurityType.Open; }

    function activate(i) {
        const it = rows[i];
        if (!it) return;
        if (tab === 0) {
            if (it.connected) { it.disconnect(); return; }
            if (!it.known && secured(it)) { pskTarget = it.name; return; }
            it.connect();
        } else {
            if (it.connected) it.disconnect();
            else if (it.paired || it.bonded) it.connect();
            else it.pair();
        }
    }
    function submitPsk(psk) {
        const n = nets.find(x => x.name === pskTarget);
        pskTarget = "";
        if (n && psk !== "") n.connectWithPsk(psk);
    }
    function move(d) {
        if (rows.length) selected = (selected + d + rows.length) % rows.length;
    }
    function setTab(t) { tab = t; selected = 0; pskTarget = ""; }

    // escaneo solo mientras el panel está abierto
    Component.onCompleted: {
        if (wifiDev) wifiDev.scannerEnabled = true;
        if (adapter && adapter.enabled) adapter.discovering = true;
        panel.forceActiveFocus();
    }
    Component.onDestruction: {
        if (wifiDev) wifiDev.scannerEnabled = false;
        if (adapter) adapter.discovering = false;
    }

    GlassPanel {
        id: panel
        width: 420
        height: 520
        radius: Theme.radiusPanelLg
        anchors.top: parent.top
        anchors.topMargin: Theme.barHeight + Theme.gutterSm
        anchors.right: parent.right
        anchors.rightMargin: Theme.edgeMargin

        focus: true
        Keys.onPressed: event => {
            if (event.key === Qt.Key_Tab || event.key === Qt.Key_Backtab) { root.setTab(1 - root.tab); event.accepted = true; }
            else if (event.key === Qt.Key_Down || event.key === Qt.Key_J) { root.move(1); event.accepted = true; }
            else if (event.key === Qt.Key_Up || event.key === Qt.Key_K) { root.move(-1); event.accepted = true; }
            else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) { root.activate(root.selected); event.accepted = true; }
        }

        MouseArea { anchors.fill: parent }

        ColumnLayout {
            anchors { fill: parent; margins: Theme.gutterLg }
            spacing: Theme.gutterMd

            // ---- pestañas ----
            RowLayout {
                Layout.fillWidth: true
                spacing: 0
                Repeater {
                    model: [{ t: "Wi-Fi", g: 0xf05a9 }, { t: "Bluetooth", g: 0xf00af }]
                    delegate: Item {
                        required property var modelData
                        required property int index
                        readonly property bool on: root.tab === index
                        Layout.fillWidth: true
                        implicitHeight: 32
                        Row {
                            anchors.centerIn: parent
                            spacing: Theme.gutterSm
                            Icon { glyph: String.fromCodePoint(modelData.g); color: on ? Theme.accent : Theme.dim }
                            Label {
                                anchors.verticalCenter: parent.verticalCenter
                                text: modelData.t
                                variant: on ? "bodyMedium" : "body"
                                color: on ? Theme.fgSelected : Theme.dim
                            }
                        }
                        Rectangle {
                            anchors { left: parent.left; right: parent.right; bottom: parent.bottom }
                            height: 2
                            color: on ? Theme.accent : Theme.surface
                        }
                        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.setTab(index) }
                    }
                }
            }

            // ---- interruptor general ----
            RowLayout {
                Layout.fillWidth: true
                Label {
                    Layout.fillWidth: true
                    text: root.tab === 0 ? "Red inalámbrica" : "Adaptador Bluetooth"
                    variant: "bodyMedium"
                    color: Theme.fgSecondary
                }
                Toggle {
                    checked: root.tab === 0 ? Networking.wifiEnabled : (root.adapter ? root.adapter.enabled : false)
                    onToggled: v => {
                        if (root.tab === 0) Networking.wifiEnabled = v;
                        else if (root.adapter) { root.adapter.enabled = v; root.adapter.discovering = v; }
                    }
                }
            }

            // ---- contenido ----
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
                    spacing: Theme.gutterXs

                    // Wi-Fi: conectada
                    Repeater {
                        model: root.tab === 0 && root.activeNet ? [root.activeNet] : []
                        delegate: NetRow { required property var modelData; net: modelData; idx: 0 }
                    }
                    Label {
                        visible: root.tab === 0 && root.otherNets.length > 0
                        text: "Redes cercanas"; variant: "hint"
                        Layout.topMargin: Theme.gutterSm
                        Layout.leftMargin: Theme.gutterSm
                    }
                    Repeater {
                        model: root.tab === 0 ? root.otherNets : []
                        delegate: NetRow {
                            required property var modelData
                            required property int index
                            net: modelData
                            idx: index + (root.activeNet ? 1 : 0)
                        }
                    }

                    // Bluetooth
                    Label {
                        visible: root.tab === 1 && root.pairedDevs.length > 0
                        text: "Dispositivos vinculados"; variant: "hint"
                        Layout.leftMargin: Theme.gutterSm
                    }
                    Repeater {
                        model: root.tab === 1 ? root.pairedDevs : []
                        delegate: BtRow { required property var modelData; required property int index; dev: modelData; idx: index }
                    }
                    RowLayout {
                        visible: root.tab === 1
                        Layout.topMargin: Theme.gutterSm
                        Layout.leftMargin: Theme.gutterSm
                        Label { text: "Dispositivos disponibles"; variant: "hint" }
                        Label {
                            visible: root.adapter && root.adapter.discovering
                            text: "Buscando..."; variant: "hint"; color: Theme.accent
                        }
                    }
                    Repeater {
                        model: root.tab === 1 ? root.nearbyDevs : []
                        delegate: BtRow { required property var modelData; required property int index; dev: modelData; idx: index + root.pairedDevs.length }
                    }

                    Label {
                        visible: (root.tab === 0 && !Networking.wifiEnabled) || (root.tab === 1 && root.adapter && !root.adapter.enabled)
                        Layout.alignment: Qt.AlignHCenter
                        Layout.topMargin: Theme.gutterXl
                        text: "Desactivado"; color: Theme.dim
                    }
                    Label {
                        visible: root.tab === 1 && !root.adapter
                        Layout.alignment: Qt.AlignHCenter
                        Layout.topMargin: Theme.gutterXl
                        text: "Sin adaptador Bluetooth"; color: Theme.dim
                    }
                }
            }

            Rectangle { Layout.fillWidth: true; height: 1; color: Theme.surface }

            RowLayout {
                Layout.fillWidth: true
                Item {
                    implicitWidth: ajustes.implicitWidth + Theme.iconSize + Theme.gutterXs
                    implicitHeight: 20
                    Row {
                        spacing: Theme.gutterXs
                        Icon { glyph: String.fromCodePoint(0xf0493); color: ajMouse.containsMouse ? Theme.fgSelected : Theme.fg }
                        Label { id: ajustes; text: "Ajustes"; variant: "label"; color: ajMouse.containsMouse ? Theme.fgSelected : Theme.fg; anchors.verticalCenter: parent.verticalCenter }
                    }
                    MouseArea {
                        id: ajMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            Panels.close();
                            Quickshell.execDetached(["kitty", "-e", root.tab === 0 ? "nmtui" : "bluetoothctl"]);
                        }
                    }
                }
                Item { Layout.fillWidth: true }
                Label { variant: "hint"; text: "Tab pestaña · ↑↓ navegar · Esc cerrar" }
            }
        }
    }

    // ---------- filas ----------
    component NetRow: Rectangle {
        id: nr
        property var net
        property int idx: 0
        readonly property bool sel: root.selected === idx
        readonly property bool askPsk: root.pskTarget === net.name

        Layout.fillWidth: true
        implicitHeight: askPsk ? 84 : 44
        radius: Theme.radiusRow
        color: sel ? Theme.selectedRow : (nrMouse.containsMouse ? Theme.surface : "transparent")
        Behavior on color { ColorAnimation { duration: Theme.durState } }
        Behavior on implicitHeight { NumberAnimation { duration: Theme.durState } }

        ColumnLayout {
            anchors { fill: parent; leftMargin: Theme.gutterMd; rightMargin: Theme.gutterMd; topMargin: 6; bottomMargin: 6 }
            spacing: Theme.gutterXs
            RowLayout {
                Layout.fillWidth: true
                spacing: Theme.gutterSm
                Icon { glyph: root.strengthGlyph(nr.net.signalStrength); color: nr.net.connected ? Theme.accent : Theme.fg }
                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 0
                    Label {
                        Layout.fillWidth: true
                        text: nr.net.name
                        variant: nr.net.connected || nr.sel ? "bodyMedium" : "body"
                        color: nr.sel ? Theme.fgSelected : (nr.net.connected ? Theme.fgSecondary : Theme.fg)
                    }
                    Label {
                        visible: nr.net.connected || nr.net.known
                        text: nr.net.connected ? "Conectado" : "Guardada"
                        variant: "label"
                        color: nr.net.connected ? Theme.success : Theme.dim
                    }
                }
                Icon { visible: root.secured(nr.net); glyph: String.fromCodePoint(0xf033e); color: Theme.dim }
            }
            RowLayout {
                visible: nr.askPsk
                Layout.fillWidth: true
                spacing: Theme.gutterSm
                Rectangle {
                    Layout.fillWidth: true
                    height: 28
                    radius: Theme.radiusRow
                    color: Theme.inputFill
                    border.width: 1
                    border.color: psk.activeFocus ? Theme.accent : Theme.hairline
                    TextInput {
                        id: psk
                        anchors { fill: parent; leftMargin: Theme.gutterSm; rightMargin: Theme.gutterSm }
                        verticalAlignment: TextInput.AlignVCenter
                        echoMode: TextInput.Password
                        color: Theme.fgInput
                        font.family: Theme.fontText
                        font.pixelSize: Theme.sizeBody
                        selectionColor: Theme.selectionBg
                        onVisibleChanged: if (visible) { text = ""; forceActiveFocus(); }
                        Keys.onReturnPressed: root.submitPsk(text)
                        Keys.onEnterPressed: root.submitPsk(text)
                        Keys.onEscapePressed: { root.pskTarget = ""; panel.forceActiveFocus(); }
                        Label {
                            visible: !psk.text
                            anchors.verticalCenter: parent.verticalCenter
                            text: "Contraseña..."; color: Theme.dim
                        }
                    }
                }
                Rectangle {
                    width: 84; height: 28; radius: Theme.radiusRow
                    color: Theme.accent
                    Label { anchors.centerIn: parent; text: "Conectar"; variant: "labelMedium"; color: Theme.bg }
                    MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.submitPsk(psk.text) }
                }
            }
        }
        MouseArea {
            id: nrMouse
            anchors.fill: parent
            anchors.bottomMargin: nr.askPsk ? 38 : 0
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onEntered: root.selected = nr.idx
            onClicked: { root.selected = nr.idx; root.activate(nr.idx); }
        }
        Connections {
            target: nr.net
            function onConnectionFailed(reason) { console.warn("Wi-Fi: falló la conexión a", nr.net.name, reason); }
        }
    }

    component BtRow: Rectangle {
        id: br
        property var dev
        property int idx: 0
        readonly property bool sel: root.selected === idx
        readonly property bool isPaired: dev.paired || dev.bonded

        Layout.fillWidth: true
        implicitHeight: 44
        radius: Theme.radiusRow
        color: sel ? Theme.selectedRow : (brMouse.containsMouse ? Theme.surface : "transparent")
        Behavior on color { ColorAnimation { duration: Theme.durState } }

        RowLayout {
            anchors { fill: parent; leftMargin: Theme.gutterMd; rightMargin: Theme.gutterMd }
            spacing: Theme.gutterSm
            Icon { glyph: String.fromCodePoint(root.btGlyph(br.dev.icon)); color: br.dev.connected ? Theme.accent : Theme.fg }
            ColumnLayout {
                Layout.fillWidth: true
                spacing: 0
                Label {
                    Layout.fillWidth: true
                    text: br.dev.name
                    variant: br.dev.connected || br.sel ? "bodyMedium" : "body"
                    color: br.sel ? Theme.fgSelected : (br.dev.connected ? Theme.fgSecondary : Theme.fg)
                }
                Label {
                    visible: br.isPaired || br.dev.pairing
                    text: br.dev.pairing ? "Vinculando..." : (br.dev.connected ? "Conectado" : "Desconectado")
                    variant: "label"
                    color: br.dev.connected ? Theme.success : Theme.dim
                }
            }
            Label {
                visible: br.dev.batteryAvailable
                text: Math.round(br.dev.battery * 100) + "%"
                variant: "label"
                color: Theme.fgSecondary
            }
        }
        MouseArea {
            id: brMouse
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onEntered: root.selected = br.idx
            onClicked: { root.selected = br.idx; root.activate(br.idx); }
        }
    }
}
