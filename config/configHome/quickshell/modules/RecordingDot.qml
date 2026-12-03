import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.data
import qs.services

Variants {
    model: Quickshell.screens

    PanelWindow {
        id: win
        required property ShellScreen modelData
        screen: modelData
        color: "transparent"

        readonly property bool micActive: Pipewire.micUsers.length > 0 && !Pipewire.sourceMuted
        readonly property bool sharing: Pipewire.screenShares.length > 0
        readonly property bool active: Pipewire.micUsers.length > 0 || sharing
        visible: active

        exclusionMode: ExclusionMode.Ignore
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.namespace: "recording-indicator"

        anchors {
            top: true
            right: true
        }

        margins {
            top: 6
            right: 6
        }

        implicitWidth: dot.width
        implicitHeight: dot.height

        mask: Region {}

        Rectangle {
            id: dot
            width: 7
            height: 7
            radius: Theme.pill(width)
            color: (win.micActive || win.sharing) ? Theme.colors.green : Theme.colors.textSubtle
        }
    }
}
