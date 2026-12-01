import Quickshell
import Quickshell.Io
import QtQuick
import Qt.labs.folderlistmodel
import Quickshell.Wayland
import qs.data
import qs.services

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

            readonly property string wallpaperDir: Wallpaper.expand(Settings.wallpaper_path)
            readonly property string cacheDir: Wallpaper.expand(Settings.cache_path)

            property real cardW: 190
            property real cardH: 340
            property real centerScale: 1.15
            property real centerWidthScale: 2.4
            property real edgeScale: 0.55
            property real gapPx: 20
            property real skewFactor: -0.18

            function scaleForOffset(offset) {
                const a = Math.abs(offset);
                if (a === 0)
                    return centerScale;
                if (a === 1)
                    return 0.9;
                if (a === 2)
                    return 0.75;
                if (a === 3)
                    return 0.7;
                if (a === 4)
                    return 0.62;
                return edgeScale;
            }

            function widthForOffset(offset) {
                return Math.abs(offset) === 0 ? cardW * centerWidthScale : cardW;
            }

            function stepBetween(o) {
                const sA = scaleForOffset(o);
                const sB = scaleForOffset(o + 1);
                const wA = widthForOffset(o);
                const wB = widthForOffset(o + 1);
                const widthTerm = (sA * wA + sB * wB) / 2;
                const shearTerm = Math.abs(skewFactor) * cardH * Math.abs(sA - sB) / 2;
                return widthTerm + shearTerm + gapPx;
            }

            function cumulativeOffset(n) {
                const steps = Math.abs(n);
                let sum = 0;
                for (let i = 0; i < steps; i++) {
                    sum += stepBetween(i);
                }
                return n < 0 ? -sum : sum;
            }

            function getThumbnailSource(fileName) {
                if (!fileName)
                    return "";
                let thumb = fileName;
                if (Wallpaper.isVideo(fileName)) {
                    const lastDot = fileName.lastIndexOf(".");
                    if (lastDot > 0)
                        thumb = fileName.substring(0, lastDot) + ".jpg";
                }
                return "file://" + cacheDir + thumb;
            }

            function getVideoPreviewSource(fileName) {
                if (!fileName)
                    return "";
                const lastDot = fileName.lastIndexOf(".");
                const base = lastDot > 0 ? fileName.substring(0, lastDot) : fileName;
                return "file://" + cacheDir + base + ".hq.jpg";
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
            WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

            Component.onCompleted: Wallpaper.syncCache()

            FileView {
                id: activeWallpaperFile
                path: Quickshell.env("HOME") + "/.cache/quickshell/current_wallpaper"
                watchChanges: false
            }

            FolderListModel {
                id: folderModel
                folder: "file://" + main.wallpaperDir
                showDirs: false
                nameFilters: ["png", "jpg", "jpeg"].concat(Settings.video_extensions).map(ext => "*." + ext)
                sortField: FolderListModel.Name
            }

            function updateBackground() {
                if (folderModel.count === 0)
                    return;
                const fileName = folderModel.get(pathView.currentIndex, "fileName");
                const fullPath = Wallpaper.isVideo(fileName)
                    ? getVideoPreviewSource(fileName)
                    : "file://" + wallpaperDir + fileName;

                if (!bgToggle) {
                    if (bgImageB.source === fullPath && bgImageB.status === Image.Ready)
                        bgToggle = true;
                    else
                        bgImageB.source = fullPath;
                } else {
                    if (bgImageA.source === fullPath && bgImageA.status === Image.Ready)
                        bgToggle = false;
                    else
                        bgImageA.source = fullPath;
                }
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

                NumberAnimation {
                    id: revealAnimation
                    target: pathView
                    property: "opacity"
                    to: 1
                    duration: 20
                    easing.type: Easing.OutCubic
                }

                function tryReveal() {
                    if (hasRevealed || !currentImageReady)
                        return;
                    hasRevealed = true;
                    revealFallback.stop();
                    revealAnimation.start();
                }

                Connections {
                    target: pathView
                    function onCurrentImageReadyChanged() {
                        pathView.tryReveal();
                    }
                }

                Timer {
                    id: revealFallback
                    interval: 600
                    repeat: false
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
                    repeat: false
                    onTriggered: {
                        if (folderModel.count === 0)
                            return;
                        const activePath = (activeWallpaperFile.text() || "").trim();
                        let matchedIndex = -1;

                        if (activePath.length > 0) {
                            for (let i = 0; i < folderModel.count; i++) {
                                if (folderModel.get(i, "filePath") === activePath) {
                                    matchedIndex = i;
                                    break;
                                }
                            }
                        }

                        if (matchedIndex === -1)
                            matchedIndex = Math.floor(folderModel.count / 2);

                        pathView.currentIndex = matchedIndex;
                        updateBackground();
                        revealFallback.restart();
                    }
                }

                Connections {
                    target: folderModel
                    function onCountChanged() {
                        initTimer.restart();
                    }
                }

                function activateCurrent() {
                    const fileName = folderModel.get(pathView.currentIndex, "fileName");
                    if (!fileName)
                        return;
                    Wallpaper.apply(main.wallpaperDir + fileName);
                    loader.active = false;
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
                    property bool isVideo: Wallpaper.isVideo(model.fileName)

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
                        border.color: delegateItem.isCurrent ? Settings.border_color : Theme.colors.border

                        Text {
                            id: alt
                            text: "Loading..."
                            color: Settings.border_color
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
                            source: main.getThumbnailSource(fileName)
                            sourceSize.width: cardW * centerWidthScale + extraW
                            sourceSize.height: height

                            transform: Matrix4x4 {
                                matrix: Qt.matrix4x4(1, -main.skewFactor, 0, main.skewFactor * main.cardH / 2, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1)
                            }

                            Timer {
                                id: retryTimer
                                interval: 1000
                                repeat: false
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

                        Rectangle {
                            anchors.top: parent.top
                            anchors.left: parent.left
                            anchors.margins: 10
                            width: 46
                            height: 18
                            radius: 4
                            color: Theme.colors.scrim
                            border.width: 1
                            border.color: Theme.colors.borderStrong
                            z: 20
                            visible: delegateItem.isVideo && img.status === Image.Ready

                            Text {
                                anchors.centerIn: parent
                                text: "VIDEO"
                                color: Theme.colors.red
                                font.family: Theme.fonts.mono
                                font.pixelSize: 9
                                font.weight: Font.Bold
                                font.letterSpacing: 1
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
                    const big = Settings.number_of_pictures > 0 ? Settings.number_of_pictures : 5;

                    if (event.key === Qt.Key_L || event.key === Qt.Key_Right) {
                        pathView.incrementCurrentIndex();
                    } else if (event.key === Qt.Key_H || event.key === Qt.Key_Left) {
                        pathView.decrementCurrentIndex();
                    } else if (event.key === Qt.Key_U) {
                        for (let i = 0; i < big; i++)
                            pathView.incrementCurrentIndex();
                    } else if (event.key === Qt.Key_D) {
                        for (let i = 0; i < big; i++)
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
