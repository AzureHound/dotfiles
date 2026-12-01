import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import qs.data

Scope {
    id: root

    property bool fading: false
    property int warnFor: 15
    property bool shown: false

    IpcHandler {
        target: "idlefade"
        function start(seconds: int): void {
            root.warnFor = seconds > 0 ? seconds : 15;
            root.fading = true;
        }
        function stop(): void {
            root.fading = false;
        }
    }

    onFadingChanged: {
        if (fading) {
            hide.stop();
            shown = true;
        } else {
            hide.restart();
        }
    }

    Timer {
        id: hide
        interval: Theme.animNormal + 50
        onTriggered: root.shown = false
    }

    LazyLoader {
        active: root.shown

        Variants {
            model: Quickshell.screens

            PanelWindow {
                required property ShellScreen modelData
                screen: modelData
                color: "transparent"
                anchors {
                    top: true
                    bottom: true
                    left: true
                    right: true
                }
                exclusionMode: ExclusionMode.Ignore
                WlrLayershell.layer: WlrLayer.Overlay
                WlrLayershell.namespace: "idle-fade"
                mask: Region {}

                Rectangle {
                    anchors.fill: parent
                    color: "black"
                    opacity: 0
                    Component.onCompleted: opacity = Qt.binding(() => root.fading ? 1 : 0)

                    Behavior on opacity {
                        NumberAnimation {
                            duration: root.fading ? root.warnFor * 1000 : Theme.animNormal
                            easing.type: root.fading ? Easing.InQuad : Easing.OutQuad
                        }
                    }
                }
            }
        }
    }
}
