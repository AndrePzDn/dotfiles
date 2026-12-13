pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Notifications

// Servidor de notificaciones (org.freedesktop.Notifications), historial persistente,
// No molestar y toasts. IPC: qs ipc call notifs status|toggleDnd|clear
Singleton {
    id: root

    property bool dnd: false
    property var items: []        // historial, más nueva primero: {uid, appName, summary, body, urgency, time, image}
    property var toasts: []       // objetos Notification vivos que se muestran como toast
    property var live: ({})       // uid -> Notification (acciones; se pierde al reiniciar)
    property var uidOf: ({})      // n.id -> uid
    property double now: Date.now()

    readonly property int count: items.length
    readonly property string soundFile: "/usr/share/sounds/freedesktop/stereo/message.oga"
    readonly property string statePath: Quickshell.env("HOME") + "/.local/state/quickshell/notifications.json"
    readonly property int maxItems: 100

    // ---------- helpers ----------
    function timeAgo(ts: double): string {
        const s = Math.max(0, Math.floor((now - ts) / 1000));
        if (s < 10) return "ahora";
        if (s < 60) return "hace " + s + " s";
        const m = Math.floor(s / 60);
        if (m < 60) return "hace " + m + " min";
        const h = Math.floor(m / 60);
        if (h < 24) return "hace " + h + " h";
        return "hace " + Math.floor(h / 24) + " d";
    }

    // imagen de la notificación o, si no trae, el ícono de la app (ruta o nombre del tema de íconos)
    function resolveIcon(n): string {
        if (n.image) return n.image;
        const names = [n.appIcon, n.desktopEntry, n.appName];
        for (const raw of names) {
            if (!raw) continue;
            if (raw.startsWith("/")) return "file://" + raw;
            if (raw.startsWith("file://")) return raw;
            const p = Quickshell.iconPath(raw, true) || Quickshell.iconPath(raw.toLowerCase(), true);
            if (p) return p.startsWith("/") ? "file://" + p : p;
        }
        return "";
    }

    function save(): void {
        // las imágenes en memoria (qsimage) no sobreviven a un reinicio
        const clean = items.map(i => i.image.indexOf("image://qsimage") === 0 ? Object.assign({}, i, { image: "" }) : i);
        file.setText(JSON.stringify({ dnd: dnd, items: clean }));
        Quickshell.execDetached(["pkill", "-RTMIN+8", "-x", "waybar"]);
    }

    function dismiss(uid: string): void {
        const n = live[uid];
        if (n) n.dismiss();
        const l = Object.assign({}, live);
        delete l[uid];
        live = l;
        items = items.filter(i => i.uid !== uid);
        toasts = toasts.filter(t => uidOf[t.id] !== uid);
        save();
    }

    function clear(): void {
        for (const k of Object.keys(live)) live[k].dismiss();
        live = ({});
        items = [];
        toasts = [];
        save();
    }

    function hideToast(n): void {
        toasts = toasts.filter(t => t !== n);
    }

    function setDnd(v: bool): void {
        dnd = v;
        save();
    }

    // ---------- servidor ----------
    NotificationServer {
        id: server
        keepOnReload: true
        bodySupported: true
        bodyMarkupSupported: true
        actionsSupported: true
        imageSupported: true
        persistenceSupported: true

        onNotification: n => {
            n.tracked = true;
            const critical = n.urgency === NotificationUrgency.Critical;
            let uid = root.uidOf[n.id];
            const entry = {
                uid: uid ?? (Date.now() + "-" + n.id),
                appName: n.appName || "Sistema",
                summary: n.summary,
                body: n.body,
                urgency: critical ? 2 : (n.urgency === NotificationUrgency.Low ? 0 : 1),
                time: Date.now(),
                image: root.resolveIcon(n)
            };
            const map = Object.assign({}, root.uidOf);
            map[n.id] = entry.uid;
            root.uidOf = map;
            const l = Object.assign({}, root.live);
            l[entry.uid] = n;
            root.live = l;

            root.items = [entry].concat(root.items.filter(i => i.uid !== entry.uid)).slice(0, root.maxItems);
            n.closed.connect(() => root.hideToast(n));

            if (!root.dnd || critical) {
                root.toasts = root.toasts.filter(t => t !== n).concat([n]);
                Quickshell.execDetached(["pw-play", root.soundFile]);
            }
            root.save();
        }
    }

    // ---------- persistencia ----------
    FileView {
        id: file
        path: root.statePath
        printErrors: false
        onLoaded: {
            try {
                const d = JSON.parse(text());
                root.items = d.items ?? [];
                root.dnd = d.dnd ?? false;
            } catch (e) {}
        }
    }
    Process {
        running: true
        command: ["mkdir", "-p", Quickshell.env("HOME") + "/.local/state/quickshell"]
    }

    Timer {
        interval: 30000
        running: true
        repeat: true
        onTriggered: root.now = Date.now()
    }

    IpcHandler {
        target: "notifs"

        // JSON para el módulo personalizado de waybar
        function status(): string {
            const c = root.count;
            return JSON.stringify({
                text: root.dnd ? "󰂛" : "󰂚",
                alt: root.dnd ? "dnd" : (c > 0 ? "has" : "none"),
                class: root.dnd ? "dnd" : (c > 0 ? "has" : "none"),
                tooltip: root.dnd ? "No molestar" : (c + " notificaciones")
            });
        }
        function toggleDnd(): void { root.setDnd(!root.dnd); }
        function clear(): void { root.clear(); }
    }

    Component.onCompleted: root.now = Date.now()
}
