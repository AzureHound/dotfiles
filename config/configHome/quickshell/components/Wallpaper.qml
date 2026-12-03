pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import qs.data

Singleton {
    id: root

    property bool ready: true
    property bool pixelateNext: false

    readonly property string wallpaperDir: {
        const cur = Settings.general.wallpaper;
        const i = cur.lastIndexOf("/");
        return (i > 0 ? cur.slice(0, i) : Quickshell.env("HOME") + "/Developer/Wallpapers") + "/";
    }
    readonly property string cacheDir: Quickshell.env("HOME") + "/.cache/quickshell/thumbs/"
    readonly property string findExpr: "-maxdepth 1 -type f \\( -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.png' -o -iname '*.webp' \\)"

    IpcHandler {
        target: "wallpaper"
        function random(): void {
            root.applyRandom();
        }
        function set(path: string): void {
            root.apply(path);
        }
    }

    function apply(wallpaperPath: string): void {
        if (!wallpaperPath)
            return;
        if (Settings.general.wallpaper !== wallpaperPath)
            ready = false;
        Settings.set("general.wallpaper", wallpaperPath);
        Quickshell.execDetached(["ln", "-sf", wallpaperPath, Quickshell.env("HOME") + "/.config/hypr/lock"]);
    }

    function applyRandom(): void {
        pixelateNext = true;
        randomProc.command = ["bash", "-c", `pick=$(find "$1" ${findExpr} ! -path "$2" | shuf -n 1); [ -z "$pick" ] && pick=$(find "$1" ${findExpr} | shuf -n 1); printf '%s' "$pick"`, "_", wallpaperDir, Settings.general.wallpaper];
        randomProc.running = true;
    }

    function syncCache(): void {
        Quickshell.execDetached(["bash", "-c", `mkdir -p "$2"; find "$1" ${findExpr} | while read -r img; do out="$2$(basename "$img")"; [ -f "$out" ] || magick "$img" -thumbnail x500 -strip -quality 85 "$out" 2>/dev/null; done`, "_", wallpaperDir, cacheDir]);
    }

    Process {
        id: randomProc
        stdout: StdioCollector {
            onStreamFinished: {
                const picked = text.trim();
                if (picked !== "")
                    root.apply(picked);
            }
        }
    }
}
