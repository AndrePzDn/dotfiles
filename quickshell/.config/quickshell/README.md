# quickshell

Paneles flotantes en QML, con el diseño de `design/` (Kanagawa y vidrio oscuro). Se inicia con Hyprland
(`modules/startup.lua`) como `QS_ICON_THEME=Adwaita quickshell`.

```
shell.qml        carga cada panel con LazyLoader y los servicios que corren siempre (toasts, batería)
Theme.qml        colores, radios, espaciado y tipografía (colores de ~/.local/state/theme/theme.json)
components/      GlassPanel, ListRow, Overlay (ventana de capa base), SearchField, Toggle, NotifCard, Icon, Label
services/        Panels (cuál está abierto + IPC), Notifs, Battery, Wallpapers, Themes, Clipboard
panels/          Launcher, ClipboardPanel, PowerMenu, WallpaperPicker, ThemePicker, NetworkPanel,
                 NotificationCenter, ToastStack
```

## IPC

```sh
qs ipc call panels toggle <power|wallpapers|themes|network|notifications|launcher|clipboard>
qs ipc call panels openTab network <0|1>     # 0 Wi-Fi, 1 Bluetooth
qs ipc call notifs status                    # JSON para waybar
qs ipc call notifs toggleDnd                 # No molestar
qs ipc call notifs clear                     # borra el historial
```

## Datos que guarda

| Qué | Dónde |
|-----|-------|
| Historial de notificaciones y estado de No molestar | `~/.local/state/quickshell/notifications.json` |
| Miniaturas de imágenes del portapapeles | `~/.cache/quickshell/clipboard/` |
| Tema activo | `~/.local/state/theme/` (lo escribe `theme-apply`) |

## Detalles

- **Fondos**: lee `~/Pictures/Wallpaper` y aplica con `awww img`.
- **Avisos de batería**: al 25 % ("Batería baja") y al 15 % ("Batería crítica"), una vez por nivel; edita `services/Battery.qml`.
- **Notificaciones**: Quickshell es el servidor (`org.freedesktop.Notifications`); si otro ya lo tiene, no recibe avisos.
- **Blur**: las reglas de capa para los paneles (`qs-*`) están en `hypr/.config/hypr/modules/layerrules.lua`.
- **Depuración**: `qs log` muestra el log; recarga automática al guardar cualquier `.qml`.
