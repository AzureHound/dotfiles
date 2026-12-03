import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.data
import qs.components

Variants {
    model: Quickshell.screens

    PanelWindow {
        id: win
        required property ShellScreen modelData
        screen: modelData
        color: Theme.colors.base

        readonly property var _wp: Wallpaper

        exclusionMode: ExclusionMode.Ignore
        WlrLayershell.layer: WlrLayer.Background
        WlrLayershell.namespace: "wallpaper"

        anchors {
            top: true
            bottom: true
            left: true
            right: true
        }

        property Image front: a
        readonly property Image back: front === a ? b : a
        property Image pendingLayer: null
        property real pixelProgress: 0.0

        function show(path: string): void {
            if (path === "")
                return;
            const url = Qt.resolvedUrl(path);
            if (front.source.toString() === url.toString() && !pendingLayer)
                return;
            const layer = front.source.toString() === "" ? front : back;
            layer.capped = false;
            layer.sourceSize = undefined;
            layer.source = url;
        }

        function commitPixelSwap(): void {
            if (!pendingLayer)
                return;
            const layer = pendingLayer;
            pendingLayer = null;
            win.front.z = 0;
            win.front.opacity = 0;
            win.front.source = "";
            layer.z = 1;
            layer.opacity = 1;
            win.front = layer;
            Wallpaper.ready = true;
        }

        readonly property string wallpaper: Settings.general.wallpaper
        onWallpaperChanged: show(wallpaper)
        Component.onCompleted: show(wallpaper)

        SequentialAnimation {
            id: pixelTransition

            NumberAnimation {
                target: win
                property: "pixelProgress"
                from: 0.0
                to: 1.0
                duration: 650
                easing.type: Easing.InCubic
            }

            ScriptAction {
                script: win.commitPixelSwap()
            }

            NumberAnimation {
                target: win
                property: "pixelProgress"
                from: 1.0
                to: 0.0
                duration: 700
                easing.type: Easing.OutCubic
            }
        }

        Item {
            id: stage
            anchors.fill: parent
            visible: !pixelTransition.running

            Layer {
                id: a
            }
            Layer {
                id: b
            }
        }

        ShaderEffectSource {
            id: stageSource
            anchors.fill: parent
            sourceItem: stage
            live: true
            hideSource: false
            smooth: false
            visible: pixelTransition.running
            readonly property real factor: Math.max(1, 1 + Math.pow(win.pixelProgress, 2) * 84)
            textureSize: Qt.size(Math.max(18, Math.round(win.width / factor)), Math.max(10, Math.round(win.height / factor)))
        }
    }

    component Layer: Image {
        id: layer
        anchors.fill: parent
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
        cache: false
        opacity: 0
        Behavior on opacity {
            enabled: !pixelTransition.running && !win.pendingLayer
            NumberAnimation {
                duration: Theme.animNormal * 3
                easing.type: Easing.InOutQuad
            }
        }

        // Decoded at its own size and scaled by the GPU: asking the decoder to
        // upscale a small wallpaper to the screen cost ~50 MB. Only an image
        // bigger than the screen is decoded again, down to cover it.
        property bool capped: false
        readonly property size screenPx: Qt.size(win.modelData.width * win.modelData.devicePixelRatio, win.modelData.height * win.modelData.devicePixelRatio)

        onStatusChanged: {
            if (status === Image.Error) {
                Wallpaper.ready = true;
                return console.error("Failed to load wallpaper:", source);
            }
            if (status !== Image.Ready)
                return;
            if (!capped && implicitWidth > screenPx.width && implicitHeight > screenPx.height) {
                capped = true;
                sourceSize = screenPx;
                return;
            }
            if (Wallpaper.pixelateNext && win.front.source.toString() !== "" && layer !== win.front) {
                Wallpaper.pixelateNext = false;
                win.pendingLayer = layer;
                pixelTransition.restart();
                return;
            }
            Wallpaper.ready = true;
            if (layer !== win.front) {
                win.front.z = 0;
                z = 1;
                win.front = layer;
            }
            opacity = 1;
        }

        onOpacityChanged: {
            if (opacity < 1 || layer !== win.front || win.back.source.toString() === "")
                return;
            win.back.opacity = 0;
            win.back.source = "";
        }
    }
}
