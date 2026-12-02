import Quickshell
import Quickshell.Io
import QtQuick
import Qt.labs.folderlistmodel
import Quickshell.Wayland
import qs.data
import qs.components

Scope {
    id: root

    IpcHandler {
        target: "wallpicker"
        function toggle(): void {
            loader.active = !loader.active;
        }
    }

    LazyLoader {
        id: loader
        active: false

        PanelWindow {
            id: main
            implicitHeight: Screen.height
            implicitWidth: Screen.width
            color: Theme.colors.base
            // color: "transparent"
            property bool bgToggle: false
            property bool applying: false

            readonly property string wallpaperDir: Wallpaper.wallpaperDir
            readonly property string cacheDir: Wallpaper.cacheDir

            readonly property real cardW: 190
            readonly property real cardH: 340
            readonly property real centerScale: 1.15
            readonly property real centerWidthScale: 2.4
            readonly property real edgeScale: 0.55
            readonly property real gapPx: 20
            readonly property real skewFactor: -0.18
            readonly property var scales: [centerScale, 0.9, 0.75, 0.7, 0.62]

            function scaleForOffset(offset) {
                return scales[Math.abs(offset)] ?? edgeScale;
            }

            function widthForOffset(offset) {
                return offset === 0 ? cardW * centerWidthScale : cardW;
            }

            function stepBetween(o) {
                const sA = scaleForOffset(o);
                const sB = scaleForOffset(o + 1);
                const widthTerm = (sA * widthForOffset(o) + sB * widthForOffset(o + 1)) / 2;
                const shearTerm = Math.abs(skewFactor) * cardH * Math.abs(sA - sB) / 2;
                return widthTerm + shearTerm + gapPx;
            }

            function cumulativeOffset(n) {
                let sum = 0;
                for (let i = 0; i < Math.abs(n); i++)
                    sum += stepBetween(i);
                return n < 0 ? -sum : sum;
            }

            anchors {
                top: true
                bottom: true
                left: true
                right: true
            }

            aboveWindows: true
            exclusionMode: "Ignore"
            exclusiveZone: 1

            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.namespace: "wallpicker"
            WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

            Component.onCompleted: Wallpaper.syncCache()

            Connections {
                target: Wallpaper
                function onReadyChanged() {
                    if (main.applying && Wallpaper.ready)
                        closeDelay.restart();
                }
            }

            Timer {
                id: closeDelay
                interval: Theme.animNormal * 3
                onTriggered: loader.active = false
            }

            Timer {
                id: closeFallback
                interval: 2500
                onTriggered: loader.active = false
            }

            FolderListModel {
                id: folderModel
                folder: "file://" + main.wallpaperDir
                showDirs: false
                nameFilters: ["*.png", "*.jpg", "*.jpeg", "*.webp"]
                sortField: FolderListModel.Name
                onCountChanged: initTimer.restart()
            }

            function updateBackground() {
                if (folderModel.count === 0)
                    return;
                const fullPath = "file://" + wallpaperDir + folderModel.get(pathView.currentIndex, "fileName");
                const target = bgToggle ? bgImageA : bgImageB;
                if (target.source === fullPath && target.status === Image.Ready)
                    bgToggle = !bgToggle;
                else
                    target.source = fullPath;
            }

            Item {
                id: backgroundLayer
                anchors.fill: parent
                opacity: pathView.opacity

                Image {
                    id: bgImageA
                    anchors.fill: parent
                    fillMode: Image.PreserveAspectCrop
                    asynchronous: true
                    cache: false
                    smooth: true
                    sourceSize.width: main.width
                    sourceSize.height: main.height
                    opacity: bgToggle ? 0.0 : 1.0
                    onStatusChanged: {
                        if (status === Image.Ready && main.bgToggle)
                            main.bgToggle = false;
                    }
                    Behavior on opacity {
                        NumberAnimation {
                            duration: 500
                            easing.type: Easing.InOutQuad
                        }
                    }
                }

                Image {
                    id: bgImageB
                    anchors.fill: parent
                    fillMode: Image.PreserveAspectCrop
                    asynchronous: true
                    cache: false
                    smooth: true
                    sourceSize.width: main.width
                    sourceSize.height: main.height
                    opacity: bgToggle ? 1.0 : 0.0
                    onStatusChanged: {
                        if (status === Image.Ready && !main.bgToggle)
                            main.bgToggle = true;
                    }
                    Behavior on opacity {
                        NumberAnimation {
                            duration: 500
                            easing.type: Easing.InOutQuad
                        }
                    }
                }

                Rectangle {
                    anchors.fill: parent
                    gradient: Gradient {
                        orientation: Gradient.Vertical
                        GradientStop {
                            position: 0.0
                            color: "#00000000"
                        }
                        GradientStop {
                            position: 0.72
                            color: "#00000000"
                        }
                        GradientStop {
                            position: 1.0
                            color: "#99000000"
                        }
                    }
                }
            }

            PathView {
                id: pathView
                anchors.fill: parent
                focus: true
                interactive: false
                visible: !main.applying

                opacity: 0
                property bool hasRevealed: false
                property bool currentImageReady: false

                model: folderModel
                pathItemCount: 11
                preferredHighlightBegin: 0.5
                preferredHighlightEnd: 0.5

                onCurrentIndexChanged: {
                    updateBackground();
                    if (!hasRevealed)
                        currentImageReady = false;
                }

                onCurrentImageReadyChanged: {
                    if (!hasRevealed && currentImageReady) {
                        hasRevealed = true;
                        revealFallback.stop();
                        revealAnimation.start();
                    }
                }

                NumberAnimation {
                    id: revealAnimation
                    target: pathView
                    property: "opacity"
                    to: 1
                    duration: 20
                    easing.type: Easing.OutCubic
                }

                Timer {
                    id: revealFallback
                    interval: 600
                    onTriggered: {
                        if (!pathView.hasRevealed) {
                            pathView.hasRevealed = true;
                            revealAnimation.start();
                        }
                    }
                }

                Timer {
                    id: initTimer
                    interval: 16
                    onTriggered: {
                        if (folderModel.count === 0)
                            return;
                        const activePath = Settings.general.wallpaper || "";
                        let matchedIndex = -1;
                        if (activePath.length > 0) {
                            for (let i = 0; i < folderModel.count; i++) {
                                if (folderModel.get(i, "filePath") === activePath) {
                                    matchedIndex = i;
                                    break;
                                }
                            }
                        }
                        pathView.currentIndex = matchedIndex === -1 ? Math.floor(folderModel.count / 2) : matchedIndex;
                        updateBackground();
                        revealFallback.restart();
                    }
                }

                function activateCurrent() {
                    const fileName = folderModel.get(pathView.currentIndex, "fileName");
                    if (!fileName)
                        return;
                    const target = main.wallpaperDir + fileName;
                    if (Settings.general.wallpaper === target) {
                        loader.active = false;
                        return;
                    }
                    main.applying = true;
                    Wallpaper.apply(target);
                    if (Wallpaper.ready)
                        closeDelay.restart();
                    else
                        closeFallback.restart();
                }

                path: Path {
                    startX: main.width / 2 + main.cumulativeOffset(-5)
                    startY: main.height / 2
                    PathAttribute {
                        name: "itemWidth"
                        value: main.widthForOffset(-5)
                    }
                    PathAttribute {
                        name: "itemScale"
                        value: main.scaleForOffset(-5)
                    }
                    PathAttribute {
                        name: "itemOpacity"
                        value: 0.0
                    }
                    PathAttribute {
                        name: "itemZ"
                        value: 0
                    }
                    PathPercent {
                        value: 0.0
                    }

                    PathLine {
                        x: main.width / 2 + main.cumulativeOffset(-4)
                        y: main.height / 2
                    }
                    PathAttribute {
                        name: "itemWidth"
                        value: main.widthForOffset(-4)
                    }
                    PathAttribute {
                        name: "itemScale"
                        value: main.scaleForOffset(-4)
                    }
                    PathAttribute {
                        name: "itemOpacity"
                        value: 0.4
                    }
                    PathAttribute {
                        name: "itemZ"
                        value: 20
                    }
                    PathPercent {
                        value: 0.1
                    }

                    PathLine {
                        x: main.width / 2 + main.cumulativeOffset(-3)
                        y: main.height / 2
                    }
                    PathAttribute {
                        name: "itemWidth"
                        value: main.widthForOffset(-3)
                    }
                    PathAttribute {
                        name: "itemScale"
                        value: main.scaleForOffset(-3)
                    }
                    PathAttribute {
                        name: "itemOpacity"
                        value: 0.65
                    }
                    PathAttribute {
                        name: "itemZ"
                        value: 40
                    }
                    PathPercent {
                        value: 0.2
                    }

                    PathLine {
                        x: main.width / 2 + main.cumulativeOffset(-2)
                        y: main.height / 2
                    }
                    PathAttribute {
                        name: "itemWidth"
                        value: main.widthForOffset(-2)
                    }
                    PathAttribute {
                        name: "itemScale"
                        value: main.scaleForOffset(-2)
                    }
                    PathAttribute {
                        name: "itemOpacity"
                        value: 0.85
                    }
                    PathAttribute {
                        name: "itemZ"
                        value: 60
                    }
                    PathPercent {
                        value: 0.3
                    }

                    PathLine {
                        x: main.width / 2 + main.cumulativeOffset(-1)
                        y: main.height / 2
                    }
                    PathAttribute {
                        name: "itemWidth"
                        value: main.widthForOffset(-1)
                    }
                    PathAttribute {
                        name: "itemScale"
                        value: main.scaleForOffset(-1)
                    }
                    PathAttribute {
                        name: "itemOpacity"
                        value: 1.0
                    }
                    PathAttribute {
                        name: "itemZ"
                        value: 80
                    }
                    PathPercent {
                        value: 0.4
                    }

                    PathLine {
                        x: main.width / 2
                        y: main.height / 2
                    }
                    PathAttribute {
                        name: "itemWidth"
                        value: main.widthForOffset(0)
                    }
                    PathAttribute {
                        name: "itemScale"
                        value: main.scaleForOffset(0)
                    }
                    PathAttribute {
                        name: "itemOpacity"
                        value: 1.0
                    }
                    PathAttribute {
                        name: "itemZ"
                        value: 100
                    }
                    PathPercent {
                        value: 0.5
                    }

                    PathLine {
                        x: main.width / 2 + main.cumulativeOffset(1)
                        y: main.height / 2
                    }
                    PathAttribute {
                        name: "itemWidth"
                        value: main.widthForOffset(1)
                    }
                    PathAttribute {
                        name: "itemScale"
                        value: main.scaleForOffset(1)
                    }
                    PathAttribute {
                        name: "itemOpacity"
                        value: 1.0
                    }
                    PathAttribute {
                        name: "itemZ"
                        value: 80
                    }
                    PathPercent {
                        value: 0.6
                    }

                    PathLine {
                        x: main.width / 2 + main.cumulativeOffset(2)
                        y: main.height / 2
                    }
                    PathAttribute {
                        name: "itemWidth"
                        value: main.widthForOffset(2)
                    }
                    PathAttribute {
                        name: "itemScale"
                        value: main.scaleForOffset(2)
                    }
                    PathAttribute {
                        name: "itemOpacity"
                        value: 0.85
                    }
                    PathAttribute {
                        name: "itemZ"
                        value: 60
                    }
                    PathPercent {
                        value: 0.7
                    }

                    PathLine {
                        x: main.width / 2 + main.cumulativeOffset(3)
                        y: main.height / 2
                    }
                    PathAttribute {
                        name: "itemWidth"
                        value: main.widthForOffset(3)
                    }
                    PathAttribute {
                        name: "itemScale"
                        value: main.scaleForOffset(3)
                    }
                    PathAttribute {
                        name: "itemOpacity"
                        value: 0.65
                    }
                    PathAttribute {
                        name: "itemZ"
                        value: 40
                    }
                    PathPercent {
                        value: 0.8
                    }

                    PathLine {
                        x: main.width / 2 + main.cumulativeOffset(4)
                        y: main.height / 2
                    }
                    PathAttribute {
                        name: "itemWidth"
                        value: main.widthForOffset(4)
                    }
                    PathAttribute {
                        name: "itemScale"
                        value: main.scaleForOffset(4)
                    }
                    PathAttribute {
                        name: "itemOpacity"
                        value: 0.4
                    }
                    PathAttribute {
                        name: "itemZ"
                        value: 20
                    }
                    PathPercent {
                        value: 0.9
                    }

                    PathLine {
                        x: main.width / 2 + main.cumulativeOffset(5)
                        y: main.height / 2
                    }
                    PathAttribute {
                        name: "itemWidth"
                        value: main.widthForOffset(5)
                    }
                    PathAttribute {
                        name: "itemScale"
                        value: main.scaleForOffset(5)
                    }
                    PathAttribute {
                        name: "itemOpacity"
                        value: 0.0
                    }
                    PathAttribute {
                        name: "itemZ"
                        value: 0
                    }
                    PathPercent {
                        value: 1.0
                    }
                }

                delegate: Item {
                    id: delegateItem
                    width: PathView.itemWidth || cardW
                    height: cardH

                    property bool isCurrent: PathView.isCurrentItem

                    scale: PathView.itemScale ?? 1.0
                    opacity: PathView.itemOpacity ?? 1.0
                    z: PathView.itemZ ?? 0

                    transform: Matrix4x4 {
                        matrix: Qt.matrix4x4(1, main.skewFactor, 0, -main.skewFactor * main.cardH / 2, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1)
                    }

                    Rectangle {
                        anchors.fill: parent
                        radius: 6
                        color: Theme.colors.surface
                        clip: true
                        border.width: delegateItem.isCurrent ? 3 : 1
                        border.color: delegateItem.isCurrent ? Theme.colors.accent : Theme.colors.border

                        Text {
                            id: alt
                            text: "Loading..."
                            color: Theme.colors.accent
                            anchors.centerIn: parent
                            font.family: Theme.fonts.mono
                            font.pixelSize: 14
                            visible: img.status !== Image.Ready
                        }

                        Image {
                            id: img
                            readonly property real extraW: Math.abs(main.skewFactor) * main.cardH
                            x: -extraW / 2
                            y: 0
                            width: parent.width + extraW
                            height: parent.height
                            fillMode: Image.PreserveAspectCrop
                            asynchronous: true
                            cache: false
                            smooth: true
                            source: fileName ? "file://" + cacheDir + fileName : ""
                            sourceSize.width: cardW * centerWidthScale + extraW
                            sourceSize.height: height

                            transform: Matrix4x4 {
                                matrix: Qt.matrix4x4(1, -main.skewFactor, 0, main.skewFactor * main.cardH / 2, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1)
                            }

                            Timer {
                                id: retryTimer
                                interval: 1000
                                onTriggered: {
                                    const s = img.source;
                                    img.source = "";
                                    img.source = s;
                                }
                            }

                            onStatusChanged: {
                                if (status === Image.Ready) {
                                    alt.text = "";
                                    if (delegateItem.isCurrent)
                                        pathView.currentImageReady = true;
                                } else if (status === Image.Error) {
                                    alt.text = "Caching";
                                    retryTimer.start();
                                }
                            }
                        }
                    }

                    MouseArea {
                        anchors.fill: parent
                        onClicked: {
                            pathView.forceActiveFocus();
                            if (pathView.currentIndex === index)
                                pathView.activateCurrent();
                            else
                                pathView.currentIndex = index;
                        }
                    }
                }

                Keys.onPressed: function (event) {
                    if (event.key === Qt.Key_L || event.key === Qt.Key_Right) {
                        pathView.incrementCurrentIndex();
                    } else if (event.key === Qt.Key_H || event.key === Qt.Key_Left) {
                        pathView.decrementCurrentIndex();
                    } else if (event.key === Qt.Key_U) {
                        for (let i = 0; i < 7; i++)
                            pathView.incrementCurrentIndex();
                    } else if (event.key === Qt.Key_D) {
                        for (let i = 0; i < 7; i++)
                            pathView.decrementCurrentIndex();
                    } else if (event.key === Qt.Key_Space || event.key === Qt.Key_Return) {
                        pathView.activateCurrent();
                    } else if (event.key === Qt.Key_Escape) {
                        loader.active = false;
                    } else {
                        return;
                    }
                    event.accepted = true;
                }
            }
        }
    }
}
