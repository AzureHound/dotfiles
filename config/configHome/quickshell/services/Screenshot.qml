pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io

Singleton {
    id: root

    property string editing: ""

    IpcHandler {
        target: "screenshot"
        function edit(path: string): void {
            if (path !== "")
                root.editing = path;
        }
    }

    function focusedScreen(): ShellScreen {
        const name = Hyprland.focusedMonitor?.name;
        if (name) {
            for (const s of Quickshell.screens) {
                if (s.name === name)
                    return s;
            }
        }
        return Quickshell.screens[0];
    }

    function editorClosed(saved: bool): void {
        const p = editing;
        editing = "";
        if (saved && p !== "")
            Quickshell.execDetached(["sh", "-c", "wl-copy --type image/png < \"$1\"", "_", p]);
    }

    function fail(msg: string): void {
        Quickshell.execDetached(["notify-send", "-u", "critical", "-a", "quickshell", "Screenshot", msg]);
    }
}
