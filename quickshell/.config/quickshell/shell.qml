//@ pragma UseQApplication
import Quickshell
import qs.panels
import qs.services

// Punto de entrada. Cada panel se carga solo cuando se abre.
ShellRoot {
    LazyLoader {
        active: Panels.current === "power"
        PowerMenu {}
    }
    LazyLoader {
        active: Panels.current === "wallpapers"
        WallpaperPicker {}
    }
    LazyLoader {
        active: Panels.current === "themes"
        ThemePicker {}
    }
    LazyLoader {
        active: Panels.current === "network"
        NetworkPanel {}
    }
    LazyLoader {
        active: Panels.current === "notifications"
        NotificationCenter {}
    }

    LazyLoader {
        active: Panels.current === "launcher"
        Launcher {}
    }
    LazyLoader {
        active: Panels.current === "clipboard"
        ClipboardPanel {}
    }

    // vigila la batería (aviso al llegar al umbral)
    property var battery: Battery

    // los toasts siempre escuchan; la ventana solo se muestra con avisos activos
    ToastStack {}
}
