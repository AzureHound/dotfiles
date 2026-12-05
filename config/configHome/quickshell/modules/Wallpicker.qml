import Quickshell
import Quickshell.Io
import QtQuick
import QtQuick.Layouts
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
            color: "transparent"
            property bool applying: false
            property string query: ""
            property bool searchVisible: false
            property var allFiles: []

            readonly property string wallpaperDir: Wallpaper.wallpaperDir
            readonly property string cacheDir: Wallpaper.cacheDir

            readonly property real cardW: 190
            readonly property real cardH: 340
            readonly property real centerScale: 1.15
            readonly property real centerWidthScale: 2.4
            readonly property real edgeScale: 0.55
            readonly property real gapPx: 20
            readonly property real skewFactor: -0.18
            readonly property real extraW: Math.abs(skewFactor) * cardH
            readonly property real halfW: width / 2
            readonly property real pathY: height * 0.68
            readonly property var scales: [centerScale, 0.9, 0.75, 0.7, 0.62]

            function fuzzyScore(q, str) {
                if (q.length === 0)
                    return 0;
                const name = str.replace(/\.[^.]+$/, "").toLowerCase();
                let qi = 0;
                let score = 0;
                let prevMatch = -2;
                for (let si = 0; si < name.length && qi < q.length; si++) {
                    if (name[si] === q[qi]) {
                        score += (si === prevMatch + 1) ? 10 : 1;
                        if (si === 0 || name[si - 1] === "-" || name[si - 1] === "_" || name[si - 1] === " ")
                            score += 6;
                        prevMatch = si;
                        qi++;
                    }
                }
                return qi === q.length ? score - (name.length - q.length) * 0.1 : -1;
            }

            readonly property var filteredFiles: {
                const q = main.query.trim().toLowerCase().replace(/\s+/g, "");
                if (q === "")
                    return main.allFiles;
                const scored = [];
                for (let i = 0; i < main.allFiles.length; i++) {
                    const f = main.allFiles[i];
                    const s = fuzzyScore(q, f);
                    if (s >= 0)
                        scored.push({
                            file: f,
                            score: s
                        });
                }
                scored.sort((a, b) => b.score - a.score);
                return scored.map(x => x.file);
            }

            onFilteredFilesChanged: {
                if (pathView.initialized && main.filteredFiles.length > 0) {
                    pathView.currentIndex = 0;
                    updateBackground();
                }
            }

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

            function openSearch(): void {
                main.searchVisible = true;
                searchInput.forceActiveFocus();
            }

            function closeSearch(): void {
                searchInput.text = "";
                main.query = "";
                main.searchVisible = false;
                pathView.forceActiveFocus();
            }

            anchors {
                top: true
                bottom: true
                left: true
                right: true
            }

            exclusionMode: "Ignore"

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
                if (!pathView.initialized || main.filteredFiles.length === 0)
                    return;
                const name = pathView.currentItem?.modelFileName || main.filteredFiles[pathView.currentIndex];
                if (!name)
                    return;
                const fullPath = "file://" + wallpaperDir + name;
                if (backgroundLayer.frontBg.source.toString() === fullPath && backgroundLayer.frontBg.status === Image.Ready)
                    return;
                const incoming = backgroundLayer.frontBg === bgImageA ? bgImageB : bgImageA;
                const outgoing = backgroundLayer.frontBg;
                outgoing.fadeAnim.stop();
                outgoing.opacity = 1.0;
                outgoing.z = 1;
                incoming.fadeAnim.stop();
                incoming.opacity = 0.0;
                incoming.z = 2;
                backgroundLayer.frontBg = incoming;
                if (incoming.source.toString() === fullPath && incoming.status === Image.Ready) {
                    incoming.fadeAnim.start();
                } else {
                    incoming.source = fullPath;
                }
            }

            Item {
                id: backgroundLayer
                anchors.fill: parent
                property Image frontBg: bgImageA

                WheelHandler {
                    acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
                    onWheel: event => {
                        if (event.angleDelta.y < 0 || event.angleDelta.x > 0)
                            pathView.incrementCurrentIndex();
                        else if (event.angleDelta.y > 0 || event.angleDelta.x < 0)
                            pathView.decrementCurrentIndex();
                    }
                }

                Image {
                    id: bgImageA
                    anchors.fill: parent
                    fillMode: Image.PreserveAspectCrop
                    asynchronous: false
                    cache: false
                    smooth: true
                    sourceSize.width: Screen.width
                    sourceSize.height: Screen.height
                    source: Settings.general.wallpaper ? "file://" + Settings.general.wallpaper : ""
                    z: 2
                    opacity: 1.0
                    property alias fadeAnim: fadeA
                    onStatusChanged: {
                        if (status === Image.Ready && backgroundLayer.frontBg === bgImageA) {
                            if (pathView.hasRevealed)
                                fadeA.start();
                            else
                                opacity = 1.0;
                        }
                    }
                    NumberAnimation on opacity {
                        id: fadeA
                        running: false
                        from: 0.0
                        to: 1.0
                        duration: 500
                        easing.type: Easing.InOutQuad
                    }
                }

                Image {
                    id: bgImageB
                    anchors.fill: parent
                    fillMode: Image.PreserveAspectCrop
                    asynchronous: false
                    cache: false
                    smooth: true
                    sourceSize.width: Screen.width
                    sourceSize.height: Screen.height
                    z: 1
                    opacity: 0.0
                    property alias fadeAnim: fadeB
                    onStatusChanged: {
                        if (status === Image.Ready && backgroundLayer.frontBg === bgImageB) {
                            if (pathView.hasRevealed)
                                fadeB.start();
                            else
                                opacity = 1.0;
                        }
                    }
                    NumberAnimation on opacity {
                        id: fadeB
                        running: false
                        from: 0.0
                        to: 1.0
                        duration: 500
                        easing.type: Easing.InOutQuad
                    }
                }
            }

            Rectangle {
                id: searchPill
                anchors {
                    top: parent.top
                    right: parent.right
                    topMargin: 36
                    rightMargin: 44
                }
                width: 260
                height: 38
                radius: height / 2
                color: "#66181926"
                border.width: 1
                border.color: "#44cad3f5"
                z: 15
                visible: opacity > 0
                opacity: main.searchVisible ? 1.0 : 0.0
                scale: main.searchVisible ? 1.0 : 0.94

                Behavior on opacity {
                    NumberAnimation {
                        duration: Theme.animFast
                    }
                }
                Behavior on scale {
                    Anim {
                        duration: Theme.animFast
                    }
                }

                RowLayout {
                    anchors {
                        fill: parent
                        leftMargin: 14
                        rightMargin: 14
                    }
                    spacing: 10

                    MyIcon {
                        icon: "system-search-symbolic"
                        size: 14
                        color: "#cad3f5"
                    }

                    TextInput {
                        id: searchInput
                        Layout.fillWidth: true
                        verticalAlignment: TextInput.AlignVCenter
                        color: "#cad3f5"
                        font.family: Theme.monoFontFamily
                        font.pixelSize: 12
                        clip: true
                        onTextChanged: main.query = text

                        StyledText {
                            anchors.fill: parent
                            verticalAlignment: Text.AlignVCenter
                            text: "Search..."
                            mono: true
                            color: "#99cad3f5"
                            font.pixelSize: 12
                            visible: searchInput.text === ""
                        }

                        Keys.onLeftPressed: pathView.decrementCurrentIndex()
                        Keys.onRightPressed: pathView.incrementCurrentIndex()
                        Keys.onPressed: event => {
                            if (event.modifiers & Qt.ControlModifier) {
                                if (event.key === Qt.Key_H || event.key === Qt.Key_K) {
                                    pathView.decrementCurrentIndex();
                                    event.accepted = true;
                                } else if (event.key === Qt.Key_L || event.key === Qt.Key_J) {
                                    pathView.incrementCurrentIndex();
                                    event.accepted = true;
                                }
                            }
                        }
                        Keys.onEscapePressed: main.closeSearch()
                        Keys.onReturnPressed: pathView.activateCurrent()
                        Keys.onEnterPressed: pathView.activateCurrent()
                        Keys.onDownPressed: pathView.forceActiveFocus()
                    }
                }
            }

            PathView {
                id: pathView
                anchors.fill: parent
                focus: true
                interactive: false
                visible: !main.applying
                highlightMoveDuration: initialized ? 220 : 0
                cacheItemCount: 6

                opacity: 0
                property bool initialized: false
                property bool hasRevealed: false
                property bool currentImageReady: false

                model: main.filteredFiles
                pathItemCount: Math.min(11, Math.max(1, main.filteredFiles.length))
                preferredHighlightBegin: 0.5
                preferredHighlightEnd: 0.5

                onCurrentIndexChanged: {
                    if (!initialized)
                        return;
                    updateBackground();
                    if (!hasRevealed)
                        currentImageReady = false;
                }

                onCurrentItemChanged: {
                    if (initialized)
                        updateBackground();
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
                    duration: 0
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
                        const list = [];
                        for (let i = 0; i < folderModel.count; i++)
                            list.push(folderModel.get(i, "fileName"));
                        main.allFiles = list;

                        const activePath = Settings.general.wallpaper || "";
                        const activeName = activePath.split("/").pop();
                        const matchedIndex = activeName.length > 0 ? list.indexOf(activeName) : -1;
                        pathView.currentIndex = matchedIndex === -1 ? Math.floor(list.length / 2) : matchedIndex;
                        Qt.callLater(() => {
                            pathView.initialized = true;
                            updateBackground();
                            revealFallback.restart();
                        });
                    }
                }

                function activateCurrent() {
                    if (main.filteredFiles.length === 0)
                        return;
                    const fileName = pathView.currentItem?.modelFileName || main.filteredFiles[pathView.currentIndex];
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
                    startX: main.halfW + main.cumulativeOffset(-5)
                    startY: main.pathY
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
                        x: main.halfW + main.cumulativeOffset(-4)
                        y: main.pathY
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
                        x: main.halfW + main.cumulativeOffset(-3)
                        y: main.pathY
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
                        x: main.halfW + main.cumulativeOffset(-2)
                        y: main.pathY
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
                        x: main.halfW + main.cumulativeOffset(-1)
                        y: main.pathY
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
                        x: main.halfW
                        y: main.pathY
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
                        x: main.halfW + main.cumulativeOffset(1)
                        y: main.pathY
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
                        x: main.halfW + main.cumulativeOffset(2)
                        y: main.pathY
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
                        x: main.halfW + main.cumulativeOffset(3)
                        y: main.pathY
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
                        x: main.halfW + main.cumulativeOffset(4)
                        y: main.pathY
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
                        x: main.halfW + main.cumulativeOffset(5)
                        y: main.pathY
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
                    required property int index
                    required property string modelData
                    width: PathView.itemWidth || cardW
                    height: cardH

                    readonly property string modelFileName: modelData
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
                            x: -main.extraW / 2
                            y: 0
                            width: parent.width + main.extraW
                            height: parent.height
                            fillMode: Image.PreserveAspectCrop
                            asynchronous: true
                            cache: true
                            smooth: !pathView.moving
                            source: modelData ? "file://" + cacheDir + modelData : ""
                            sourceSize.width: cardW * centerWidthScale + main.extraW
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
                    } else if (event.key === Qt.Key_Slash) {
                        main.openSearch();
                    } else if (event.key === Qt.Key_Space || event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
                        pathView.activateCurrent();
                    } else if (event.key === Qt.Key_Escape) {
                        if (main.searchVisible)
                            main.closeSearch();
                        else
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
