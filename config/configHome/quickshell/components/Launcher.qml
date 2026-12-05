import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Widgets
import Quickshell.Wayland
import qs.data

PanelWindow {
    id: win

    required property string namespace
    required property string tabLabel
    required property var model
    property string query: ""
    property int currentIndex: 0

    signal accepted(var item)
    signal closed

    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.namespace: win.namespace
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }

    onQueryChanged: currentIndex = 0
    onTabLabelChanged: currentIndex = 0

    function moveUp(): void {
        if (!model || model.length === 0)
            return;
        currentIndex = (currentIndex - 1 + model.length) % model.length;
        listView.positionViewAtIndex(currentIndex, ListView.Contain);
    }

    function moveDown(): void {
        if (!model || model.length === 0)
            return;
        currentIndex = (currentIndex + 1) % model.length;
        listView.positionViewAtIndex(currentIndex, ListView.Contain);
    }

    function selectCurrent(): void {
        if (!model || model.length === 0)
            return;
        const item = model[currentIndex];
        if (item)
            accepted(item);
    }

    MouseArea {
        anchors.fill: parent
        onClicked: win.closed()
    }

    Rectangle {
        id: frame
        anchors.centerIn: parent
        width: 500
        height: box.implicitHeight + 60
        radius: 10
        color: "#f524273a"
        border.width: 2
        border.color: "#69b7bdf8"
        antialiasing: true

        MouseArea {
            anchors.fill: parent
        }

        ColumnLayout {
            id: box
            anchors {
                left: parent.left
                right: parent.right
                top: parent.top
                margins: 30
            }
            spacing: 15

            RowLayout {
                Layout.fillWidth: true
                spacing: 15

                Rectangle {
                    implicitWidth: 46
                    implicitHeight: 46
                    radius: 7
                    color: "#494d64"

                    MyIcon {
                        anchors.centerIn: parent
                        icon: "system-search-symbolic"
                        size: 16
                        color: "#cad3f5"
                    }
                }

                Rectangle {
                    Layout.fillWidth: true
                    implicitHeight: 46
                    radius: 7
                    color: "#494d64"

                    TextInput {
                        id: searchInput
                        anchors {
                            fill: parent
                            leftMargin: 16
                            rightMargin: 16
                        }
                        verticalAlignment: TextInput.AlignVCenter
                        color: "#cad3f5"
                        font.family: Theme.monoFontFamily
                        font.pixelSize: 14
                        clip: true
                        focus: true
                        onTextChanged: win.query = text

                        Component.onCompleted: forceActiveFocus()

                        StyledText {
                            anchors.fill: parent
                            verticalAlignment: Text.AlignVCenter
                            text: "Search..."
                            mono: true
                            color: "#cad3f5"
                            font.pixelSize: 14
                            visible: searchInput.text === ""
                        }

                        Keys.onUpPressed: win.moveUp()
                        Keys.onDownPressed: win.moveDown()
                        Keys.onPressed: event => {
                            if ((event.modifiers & Qt.ControlModifier) && event.key === Qt.Key_K) {
                                win.moveUp();
                                event.accepted = true;
                            } else if ((event.modifiers & Qt.ControlModifier) && event.key === Qt.Key_J) {
                                win.moveDown();
                                event.accepted = true;
                            }
                        }
                        Keys.onReturnPressed: win.selectCurrent()
                        Keys.onEnterPressed: win.selectCurrent()
                        Keys.onEscapePressed: win.closed()
                    }
                }
            }

            Rectangle {
                Layout.fillWidth: true
                implicitHeight: 38
                radius: 7
                color: "#dce0f8"

                StyledText {
                    anchors.centerIn: parent
                    text: win.tabLabel
                    mono: true
                    font.pixelSize: 13
                    font.weight: Font.DemiBold
                    color: "#24273a"
                }
            }

            ListView {
                id: listView
                Layout.fillWidth: true
                implicitHeight: 380
                clip: true
                spacing: 10
                model: win.model
                currentIndex: win.currentIndex
                highlightFollowsCurrentItem: false

                delegate: Clickable {
                    required property var modelData
                    required property int index
                    readonly property bool isSelected: win.currentIndex === index

                    width: listView.width
                    implicitHeight: 68
                    radius: 7
                    color: "transparent"

                    Rectangle {
                        anchors.fill: parent
                        radius: 7
                        visible: isSelected || hovered
                        gradient: Gradient {
                            orientation: Gradient.Horizontal
                            GradientStop {
                                position: 0.0
                                color: "#363a4f"
                            }
                            GradientStop {
                                position: 1.0
                                color: isSelected ? "#636889" : "#363a4f"
                            }
                        }
                    }

                    onHoveredChanged: if (hovered && !listView.moving)
                        win.currentIndex = index
                    onClicked: {
                        win.currentIndex = index;
                        win.selectCurrent();
                    }

                    RowLayout {
                        anchors {
                            fill: parent
                            margins: 10
                        }
                        spacing: 10

                        IconImage {
                            asynchronous: true
                            implicitSize: 48
                            source: modelData.iconSource
                        }

                        StyledText {
                            Layout.fillWidth: true
                            text: modelData.label
                            mono: true
                            font.pixelSize: 14
                            color: "#cad3f5"
                            elide: Text.ElideRight
                        }
                    }
                }
            }
        }
    }
}
