import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import qs.data
import qs.services

Variants {
    model: Quickshell.screens

    PanelWindow {
        id: win
        required property ShellScreen modelData
        screen: modelData
        color: Theme.colors.base

        exclusionMode: ExclusionMode.Ignore
        WlrLayershell.layer: WlrLayer.Background
        WlrLayershell.namespace: "wallpaper"

        anchors {
            top: true
            bottom: true
            left: true
            right: true
        }

        function show(path: string): void {
            if (path === "")
                return;
            if (Wallpaper.isVideo(path)) {
                bg.source = "";
                return;
            }
            const url = path.startsWith("file://") ? path : "file://" + path;
            if (bg.source.toString() === url)
                return;
            bg.source = url;
        }

        readonly property string wallpaper: Settings.wallpaper
        onWallpaperChanged: show(wallpaper)
        Component.onCompleted: show(wallpaper)

        FileView {
            path: Quickshell.env("HOME") + "/.cache/quickshell/current_wallpaper"
            watchChanges: false
            onLoaded: {
                if (Settings.wallpaper === "") {
                    const p = text().trim();
                    if (p !== "")
                        Settings.wallpaper = p;
                }
            }
        }

        Image {
            id: bg
            anchors.fill: parent
            fillMode: Image.PreserveAspectCrop
            asynchronous: true
            cache: false
            sourceSize: Qt.size(win.modelData.width * win.modelData.devicePixelRatio, win.modelData.height * win.modelData.devicePixelRatio)

            onStatusChanged: {
                if (status === Image.Error)
                    console.error("Failed to load wallpaper:", source);
            }
        }
    }
}
