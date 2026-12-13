pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

// Colores y medidas del diseño. Los colores salen de ~/.local/state/theme/theme.json
// (lo escribe `theme-apply`); si no existe se usa Kanagawa Dragon.
Singleton {
    id: root

    // --- colores (roles) ---
    property color bg: "#181616"
    property color bgAlt: "#12120f"
    property color fg: "#c5c9c5"
    property color fgSecondary: "#DCD7BA"
    property color fgSelected: "#F2D9A2"
    property color fgInput: "#c8c093"
    property color dim: "#727169"
    property color surface: "#393836"
    property color selectionBg: "#2d4f67"
    property color accent: "#7fb4ca"
    property color accent2: "#938aa9"
    property color success: "#87a987"
    property color warning: "#e6c384"
    property color error: "#e46876"
    property var ansi: []
    // respaldo para vistas previas mientras carga la lista de temas
    readonly property var fallbackColors: ({
        bg: "#181616", fg: "#c5c9c5", fgSecondary: "#DCD7BA", dim: "#727169", surface: "#393836",
        accent: "#7fb4ca", success: "#87a987", warning: "#e6c384", error: "#e46876"
    })

    // --- derivados del diseño ---
    readonly property color panelTop: Qt.rgba(bg.r, bg.g, bg.b, 0.96)
    readonly property color panelBottom: Qt.rgba(bg.r, bg.g, bg.b, 0.68)
    readonly property color hairline: Qt.rgba(1, 1, 1, 0.08)
    readonly property color selectedRow: Qt.rgba(accent.r, accent.g, accent.b, 0.20)
    readonly property color selectedHighlight: Qt.rgba(1, 1, 1, 0.08)
    readonly property color inputFill: Qt.rgba(1, 1, 1, 0.06)
    readonly property color inputBorder: Qt.rgba(selectionBg.r, selectionBg.g, selectionBg.b, 0.8)

    // --- radios ---
    readonly property int radiusSm: 4
    readonly property int radiusRow: 10
    readonly property int radiusRowLg: 12
    readonly property int radiusPanelSm: 14
    readonly property int radiusPanelLg: 22

    // --- espaciado (rejilla de 8px) ---
    readonly property int gutter2xs: 2
    readonly property int gutterXs: 4
    readonly property int gutterSm: 8
    readonly property int gutterMd: 12
    readonly property int gutterLg: 16
    readonly property int gutterXl: 24
    readonly property int edgeMargin: 12
    readonly property int barHeight: 44

    // --- tipografía ---
    readonly property string fontText: "SF Pro Text"
    readonly property string fontIcon: "SFMono Nerd Font"
    readonly property int sizeTitle: 14
    readonly property int sizeBody: 13
    readonly property int sizeLabel: 12
    readonly property int iconSize: 18

    // --- movimiento ---
    readonly property int durState: 90
    readonly property int durEnter: 180
    readonly property int durExit: 120

    function apply(text) {
        let data;
        try {
            data = JSON.parse(text);
        } catch (e) {
            console.warn("Theme: JSON inválido en theme.json:", e);
            return;
        }
        const c = data.colors || {};
        for (const key of Object.keys(c)) {
            if (key in root)
                root[key] = c[key];
        }
        root.ansi = data.ansi || [];
    }

    FileView {
        path: Quickshell.env("HOME") + "/.local/state/theme/theme.json"
        watchChanges: true
        onFileChanged: reload()
        onLoaded: root.apply(text())
    }
}
