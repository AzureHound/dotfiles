import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Widgets
import Quickshell.Wayland
import qs.data

PanelWindow {
    id: win

    required property var model
    property string query: ""
    property bool searchVisible: false

    signal accepted(var item)
    signal dismissed

    readonly property var currentItem: (model && model.length > 0 && carousel.currentIndex >= 0 && carousel.currentIndex < model.length) ? model[carousel.currentIndex] : null
    readonly property string targetBgSource: currentItem ? (currentItem.heroSource || currentItem.wideSource || currentItem.coverSource || "") : ""

    readonly property real cardH: Math.round(win.height * 0.30)
    readonly property real activeCardH: cardH + 18
    readonly property real portraitW: Math.round(cardH * (2.0 / 3.0))
    readonly property real wideW: Math.round(activeCardH * (16.0 / 9.0))
    readonly property real cardGap: 14

    function resetCarousel(): void {
        carousel.ready = false;
        if (win.model && win.model.length > 0) {
            carousel.currentIndex = 0;
            carousel.positionViewAtBeginning();
        }
        Qt.callLater(() => {
            carousel.ready = true;
        });
    }

    function syncBackground(): void {
        const currentBg = bgRepeater.itemAt(backgroundLayer.activeSlot);
        if (!targetBgSource) {
            if (currentBg) {
                currentBg.fadeAnim.stop();
                currentBg.opacity = 0.0;
                currentBg.source = "";
            }
            return;
        }
        if (currentBg && currentBg.source.toString() === targetBgSource)
            return;
        const nextSlot = backgroundLayer.activeSlot === 0 ? 1 : 0;
        const incoming = bgRepeater.itemAt(nextSlot);
        if (!incoming)
            return;
        if (currentBg) {
            currentBg.fadeAnim.stop();
            currentBg.opacity = currentBg.status === Image.Ready ? 1.0 : 0.0;
            currentBg.z = 1;
        }
        incoming.fadeAnim.stop();
        incoming.opacity = 0.0;
        incoming.z = 2;
        backgroundLayer.activeSlot = nextSlot;
        incoming.source = "";
        incoming.source = targetBgSource;
    }

    function moveLeft(): void {
        if (carousel.count > 0 && carousel.currentIndex > 0)
            carousel.currentIndex -= 1;
    }

    function moveRight(): void {
        if (carousel.count > 0 && carousel.currentIndex < carousel.count - 1)
            carousel.currentIndex += 1;
    }

    function openSearch(): void {
        win.searchVisible = true;
        searchInput.forceActiveFocus();
    }

    function closeSearch(): void {
        searchInput.text = "";
        win.query = "";
        win.searchVisible = false;
        carousel.forceActiveFocus();
    }

    function selectCurrent(): void {
        if (win.currentItem)
            win.accepted(win.currentItem);
    }

    onTargetBgSourceChanged: syncBackground()

    implicitHeight: Screen.height
    implicitWidth: Screen.width
    color: "#181926"
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.namespace: "game-launcher"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }

    onModelChanged: resetCarousel()
    Component.onCompleted: resetCarousel()

    WheelHandler {
        acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
        onWheel: event => {
            if (event.angleDelta.y < 0 || event.angleDelta.x > 0)
                win.moveRight();
            else if (event.angleDelta.y > 0 || event.angleDelta.x < 0)
                win.moveLeft();
        }
    }

    Item {
        id: backgroundLayer
        anchors.fill: parent
        clip: true
        property int activeSlot: 0

        Repeater {
            id: bgRepeater
            model: 2
            onItemAdded: (index, item) => {
                if (index === 1)
                    win.syncBackground();
            }

            Image {
                id: img
                required property int index
                anchors.fill: parent
                fillMode: Image.PreserveAspectCrop
                asynchronous: true
                cache: true
                smooth: true
                scale: 1.04
                z: index === 0 ? 2 : 1
                opacity: index === 0 ? 1.0 : 0.0
                property alias fadeAnim: fade

                SequentialAnimation on scale {
                    running: win.visible
                    loops: Animation.Infinite
                    NumberAnimation {
                        from: 1.02
                        to: 1.09
                        duration: 11000
                        easing.type: Easing.InOutSine
                    }
                    NumberAnimation {
                        from: 1.09
                        to: 1.02
                        duration: 11000
                        easing.type: Easing.InOutSine
                    }
                }

                SequentialAnimation on x {
                    running: win.visible
                    loops: Animation.Infinite
                    NumberAnimation {
                        from: -14
                        to: 14
                        duration: 14000
                        easing.type: Easing.InOutSine
                    }
                    NumberAnimation {
                        from: 14
                        to: -14
                        duration: 14000
                        easing.type: Easing.InOutSine
                    }
                }

                onStatusChanged: {
                    if (status === Image.Ready && backgroundLayer.activeSlot === img.index)
                        fade.start();
                }

                NumberAnimation on opacity {
                    id: fade
                    running: false
                    from: 0.0
                    to: 1.0
                    duration: 350
                    easing.type: Easing.InOutQuad
                }
            }
        }

        Rectangle {
            anchors {
                left: parent.left
                right: parent.right
                bottom: parent.bottom
            }
            height: Math.round(win.height * 0.45)
            z: 3
            gradient: Gradient {
                orientation: Gradient.Vertical
                GradientStop {
                    position: 0.0
                    color: "#00181926"
                }
                GradientStop {
                    position: 1.0
                    color: "#aa181926"
                }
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
        opacity: win.searchVisible ? 1.0 : 0.0
        scale: win.searchVisible ? 1.0 : 0.94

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
                onTextChanged: win.query = text

                StyledText {
                    anchors.fill: parent
                    verticalAlignment: Text.AlignVCenter
                    text: "Search..."
                    mono: true
                    color: "#99cad3f5"
                    font.pixelSize: 12
                    visible: searchInput.text === ""
                }

                Keys.onLeftPressed: win.moveLeft()
                Keys.onRightPressed: win.moveRight()
                Keys.onPressed: event => {
                    if (event.modifiers & Qt.ControlModifier) {
                        if (event.key === Qt.Key_H || event.key === Qt.Key_K) {
                            win.moveLeft();
                            event.accepted = true;
                        } else if (event.key === Qt.Key_L || event.key === Qt.Key_J) {
                            win.moveRight();
                            event.accepted = true;
                        }
                    }
                }
                Keys.onEscapePressed: win.closeSearch()
                Keys.onReturnPressed: win.selectCurrent()
                Keys.onEnterPressed: win.selectCurrent()
                Keys.onDownPressed: carousel.forceActiveFocus()
            }
        }
    }

    Item {
        id: logoAnchor
        anchors {
            left: parent.left
            leftMargin: 44
            bottom: carousel.top
            bottomMargin: 28
        }
        width: 440
        height: 140
        z: 10
        visible: win.currentItem !== null

        Image {
            id: logoImg
            anchors {
                left: parent.left
                bottom: parent.bottom
            }
            width: parent.width
            height: parent.height
            source: win.currentItem ? (win.currentItem.logoSource ?? "") : ""
            sourceSize: Qt.size(width, height)
            fillMode: Image.PreserveAspectFit
            horizontalAlignment: Image.AlignLeft
            verticalAlignment: Image.AlignBottom
            asynchronous: true
            smooth: true
            visible: status === Image.Ready && source !== ""
        }

        StyledText {
            anchors {
                left: parent.left
                bottom: parent.bottom
            }
            width: parent.width
            text: win.currentItem ? win.currentItem.label : ""
            mono: true
            font.pixelSize: 34
            font.weight: Font.Bold
            color: "#cad3f5"
            elide: Text.ElideRight
            visible: !logoImg.visible
        }
    }

    ListView {
        id: carousel
        property bool ready: false

        anchors {
            left: parent.left
            right: parent.right
            bottom: parent.bottom
            leftMargin: 44
            bottomMargin: 44
        }
        height: win.activeCardH
        z: 5
        focus: true
        interactive: false
        orientation: ListView.Horizontal
        spacing: win.cardGap
        clip: false
        boundsBehavior: Flickable.StopAtBounds
        highlightRangeMode: ListView.StrictlyEnforceRange
        preferredHighlightBegin: 0
        preferredHighlightEnd: win.wideW
        highlightMoveDuration: ready ? 220 : 0

        model: win.model

        Component.onCompleted: forceActiveFocus()

        delegate: Item {
            id: delegateItem

            required property int index
            required property var modelData

            readonly property bool isCurrent: ListView.isCurrentItem

            width: isCurrent ? win.wideW : win.portraitW
            height: win.activeCardH
            z: isCurrent ? 2 : 0

            Behavior on width {
                enabled: carousel.ready
                NumberAnimation {
                    duration: 200
                    easing.type: Easing.OutCubic
                }
            }

            Clickable {
                id: card
                width: parent.width
                height: delegateItem.isCurrent ? win.activeCardH : win.cardH
                y: (parent.height - height) / 2
                radius: 0
                color: "#24273a"

                Behavior on height {
                    enabled: carousel.ready
                    NumberAnimation {
                        duration: 200
                        easing.type: Easing.OutCubic
                    }
                }

                onClicked: {
                    carousel.forceActiveFocus();
                    if (carousel.currentIndex === delegateItem.index)
                        win.selectCurrent();
                    else
                        carousel.currentIndex = delegateItem.index;
                }

                Image {
                    id: wideImg
                    anchors.fill: parent
                    source: delegateItem.isCurrent ? (delegateItem.modelData.heroSource || delegateItem.modelData.wideSource || delegateItem.modelData.coverSource) : ""
                    sourceSize: Qt.size(Math.round(win.wideW * 1.5), Math.round(win.activeCardH * 1.5))
                    fillMode: Image.PreserveAspectCrop
                    asynchronous: true
                    smooth: true
                    visible: delegateItem.isCurrent && status === Image.Ready
                }

                Image {
                    id: portraitImg
                    anchors.fill: parent
                    source: delegateItem.modelData.coverSource || delegateItem.modelData.wideSource || delegateItem.modelData.heroSource
                    sourceSize: Qt.size(Math.round(win.portraitW * 1.5), Math.round(win.cardH * 1.5))
                    fillMode: Image.PreserveAspectCrop
                    asynchronous: true
                    smooth: true
                    visible: !wideImg.visible && status === Image.Ready
                }

                ColumnLayout {
                    anchors.centerIn: parent
                    width: parent.width - 24
                    spacing: 10
                    visible: !wideImg.visible && !portraitImg.visible

                    IconImage {
                        Layout.alignment: Qt.AlignHCenter
                        implicitSize: 64
                        source: delegateItem.modelData.fallbackIcon
                    }

                    StyledText {
                        Layout.fillWidth: true
                        horizontalAlignment: Text.AlignHCenter
                        text: delegateItem.modelData.label
                        mono: true
                        font.pixelSize: 13
                        font.weight: Font.DemiBold
                        color: "#cad3f5"
                        wrapMode: Text.WordWrap
                        maximumLineCount: 2
                        elide: Text.ElideRight
                    }
                }
            }
        }

        Keys.onPressed: function (event) {
            if (event.key === Qt.Key_L || event.key === Qt.Key_Right) {
                win.moveRight();
            } else if (event.key === Qt.Key_H || event.key === Qt.Key_Left) {
                win.moveLeft();
            } else if (event.key === Qt.Key_U) {
                for (let i = 0; i < 6; i++)
                    win.moveRight();
            } else if (event.key === Qt.Key_D) {
                for (let i = 0; i < 6; i++)
                    win.moveLeft();
            } else if (event.key === Qt.Key_Slash) {
                win.openSearch();
            } else if (event.key === Qt.Key_Space || event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
                win.selectCurrent();
            } else if (event.key === Qt.Key_Escape) {
                if (win.searchVisible)
                    win.closeSearch();
                else
                    win.dismissed();
            } else {
                return;
            }
            event.accepted = true;
        }
    }
}
