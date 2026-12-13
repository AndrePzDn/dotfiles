import QtQuick
import qs

// Texto de la interfaz. variant: "body" | "bodyMedium" | "title" | "label" | "labelMedium" | "hint"
Text {
    property string variant: "body"

    color: variant === "hint" ? Theme.dim : (variant === "title" ? Theme.fgSecondary : Theme.fg)
    font.family: Theme.fontText
    font.pixelSize: (variant === "title") ? Theme.sizeTitle
                  : (variant === "label" || variant === "labelMedium" || variant === "hint") ? Theme.sizeLabel
                  : Theme.sizeBody
    font.weight: (variant === "title") ? Font.DemiBold
               : (variant === "bodyMedium" || variant === "labelMedium") ? Font.Medium
               : Font.Normal
    elide: Text.ElideRight
    renderType: Text.NativeRendering
}
