import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import qs.data
import qs.components as Components

Scope {
    id: root

    function toggle(): void {
        if (loader.active) {
            loader.active = false;
            return;
        }
        Hyprland.refreshToplevels();
        loader.active = true;
    }

    IpcHandler {
        target: "windows"
        function toggle(): void {
            root.toggle();
        }
    }

    LazyLoader {
        id: loader
        active: false

        Components.Launcher {
            namespace: "windows"
            tabLabel: "Windows"

            readonly property var windows: {
                return [...Hyprland.toplevels.values].filter(t => t.lastIpcObject?.workspace?.id !== undefined).map(t => {
                    const ipc = t.lastIpcObject ?? {};
                    const ws = t.workspace?.name ?? ipc.workspace?.name ?? "";
                    const cls = t.appId || ipc.class || "";
                    const initialCls = ipc.initialClass || "";
                    const title = t.title || ipc.title || "";
                    const rawAddr = String(t.address || ipc.address || "").trim();
                    const addr = rawAddr === "" ? "" : (rawAddr.startsWith("0x") ? rawAddr : `0x${rawAddr}`);
                    const entry = DesktopEntries.heuristicLookup(cls) ?? (initialCls !== "" ? DesktopEntries.heuristicLookup(initialCls) : null);
                    const appName = entry?.name || (cls !== "" ? cls.charAt(0).toUpperCase() + cls.slice(1) : "");
                    const label = ws !== "" ? `${ws} · ${appName} · ${title}` : `${appName} · ${title}`;
                    return {
                        toplevel: t,
                        address: addr,
                        label: label,
                        searchText: `${label} ${cls}`.toLowerCase(),
                        iconSource: Quickshell.iconPath(Utils.getIcon(entry?.icon ?? cls), "application-x-executable")
                    };
                });
            }

            model: {
                const q = query.trim().toLowerCase();
                if (q === "")
                    return windows;
                return windows.filter(item => item.searchText.includes(q));
            }

            onClosed: loader.active = false
            onAccepted: item => {
                const t = item.toplevel;
                const addr = item.address;
                loader.active = false;
                if (t && t.workspace)
                    t.workspace.activate();
                if (addr !== "")
                    Hyprland.dispatch(`hl.dsp.focus({ window = "address:${addr}" })`);
            }
        }
    }
}
