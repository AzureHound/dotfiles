import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import qs.data
import qs.components as Components

Scope {
    id: root

    property string mode: "apps"

    function openMode(targetMode: string): void {
        if (loader.active && root.mode === targetMode) {
            loader.active = false;
            return;
        }
        root.mode = targetMode;
        if (targetMode === "windows")
            Hyprland.refreshToplevels();
        loader.active = true;
    }

    IpcHandler {
        target: "launcher"
        function toggle(): void {
            root.openMode("apps");
        }
        function apps(): void {
            root.openMode("apps");
        }
        function windows(): void {
            root.openMode("windows");
        }
        function open(): void {
            root.openMode("apps");
        }
        function close(): void {
            loader.active = false;
        }
    }

    LazyLoader {
        id: loader
        active: false

        Components.Launcher {
            id: picker
            namespace: root.mode === "windows" ? "windows" : "launcher"
            tabLabel: root.mode === "windows" ? "Windows" : "Apps"

            readonly property var allApps: {
                const list = [...DesktopEntries.applications.values].filter(a => !a.noDisplay);
                list.sort((a, b) => a.name.localeCompare(b.name));
                return list.map(a => ({
                            kind: "app",
                            entry: a,
                            label: a.name ?? "",
                            searchText: `${a.name ?? ""} ${a.genericName ?? ""} ${a.comment ?? ""}`.toLowerCase(),
                            iconSource: Quickshell.iconPath(Utils.getIcon(a.icon ?? ""), "application-x-executable")
                        }));
            }

            readonly property var allWindows: {
                return [...Hyprland.toplevels.values].filter(hc => (hc.lastIpcObject?.mapped ?? true) && !(hc.lastIpcObject?.hidden ?? false)).map(hc => {
                    const ipc = hc.lastIpcObject ?? {};
                    const ws = hc.workspace?.name ?? ipc.workspace?.name ?? "";
                    const cls = ipc.class ?? "";
                    const title = hc.title || ipc.title || "";
                    const role = ipc.role ?? "";
                    const rawAddr = hc.address ?? ipc.address ?? "";
                    const address = rawAddr === "" ? "" : (String(rawAddr).startsWith("0x") ? String(rawAddr) : `0x${rawAddr}`);
                    const prefix = ws !== "" ? `${ws} · ${cls}` : cls;
                    const label = prefix !== "" && title !== "" ? `${prefix} · ${title}` : (title || prefix);
                    const entry = DesktopEntries.heuristicLookup(cls);
                    return {
                        kind: "window",
                        address: address,
                        workspace: ws,
                        label: label,
                        searchText: `${title} ${cls} ${role} ${ws}`.toLowerCase(),
                        iconSource: Quickshell.iconPath(Utils.getIcon(entry?.icon ?? cls), "application-x-executable")
                    };
                });
            }

            model: {
                const items = root.mode === "windows" ? allWindows : allApps;
                const q = query.trim().toLowerCase();
                if (q === "")
                    return items;
                return items.filter(item => item.searchText.includes(q));
            }

            onClosed: loader.active = false
            onAccepted: item => {
                loader.active = false;
                if (item.kind === "window") {
                    if (item.address !== "")
                        Quickshell.execDetached(["hyprctl", "dispatch", "focuswindow", `address:${item.address}`]);
                } else {
                    item.entry.execute();
                }
            }
        }
    }
}
