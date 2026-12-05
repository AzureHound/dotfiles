import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import Quickshell.Io
import Quickshell.Services.Notifications as QsNotifications
import qs.data
import qs.components
import qs.services

Scope {
    id: root

    property bool osdShown: false
    property string osdKind: "sink" // sink | source | brightness
    property real customBrightness: 0
    readonly property bool osdMuted: osdKind === "sink" ? Pipewire.sinkMuted : osdKind === "source" ? Pipewire.sourceMuted : false
    readonly property real osdVolume: osdKind === "sink" ? Pipewire.sinkVolume : osdKind === "source" ? Pipewire.sourceVolume : (Brightness.available ? Brightness.brightness : root.customBrightness)
    readonly property string osdIcon: osdKind === "sink" ? Pipewire.sinkIcon : osdKind === "source" ? Pipewire.sourceIcon : Brightness.icon
    readonly property color osdTint: "#b7bdf8"

    property var currentNotification: null
    property bool toastShown: false
    readonly property int toastTimeout: Settings.notifications.toast_timeout * 1000

    Connections {
        target: Pipewire
        function onSinkVolumeChanged() {
            if (Settings.osd.volume)
                root.showOsd("sink");
        }
        function onSinkMutedChanged() {
            if (Settings.osd.volume)
                root.showOsd("sink");
        }
        function onSourceVolumeChanged() {
            if (Settings.osd.mic)
                root.showOsd("source");
        }
        function onSourceMutedChanged() {
            if (Settings.osd.mic)
                root.showOsd("source");
        }
    }

    Connections {
        target: Brightness
        // `available` flips true after the startup read, so that read doesn't pop the OSD
        function onBrightnessChanged() {
            if (Brightness.available && Settings.osd.brightness)
                root.showOsd("brightness");
        }
    }

    Connections {
        target: Notifications
        function onToast(notification: var): void {
            root.currentNotification = notification;
            root.toastShown = true;
            toastProgress.restart();
        }
    }

    function showOsd(kind: string): void {
        root.osdKind = kind;
        root.osdShown = true;
        osdHideTimer.restart();
    }

    IpcHandler {
        target: "osd"
        function brightness(value: int): void {
            if (!Settings.osd.brightness)
                return;
            root.customBrightness = Math.max(0, Math.min(100, value)) / 100.0;
            root.showOsd("brightness");
        }
    }

    Timer {
        id: osdHideTimer
        interval: 1000
        onTriggered: root.osdShown = false
    }

    PanelWindow {
        id: osdWindow

        visible: root.osdShown
        color: "transparent"

        WlrLayershell.namespace: "osd"
        WlrLayershell.layer: WlrLayer.Overlay
        exclusionMode: ExclusionMode.Ignore

        anchors.bottom: true
        margins.bottom: 10
        implicitWidth: 400
        implicitHeight: 20

        Rectangle {
            id: osdPill
            anchors.fill: parent
            color: "#363a4f"

            Rectangle {
                anchors {
                    left: parent.left
                    top: parent.top
                    bottom: parent.bottom
                }
                width: parent.width * Math.min(root.osdVolume, 1.0)
                color: root.osdMuted ? Theme.colors.textSubtle : root.osdTint
            }
        }
    }

    PanelWindow {
        id: toastWindow

        visible: root.currentNotification !== null && (root.toastShown || toastSlot.opacity > 0)
        color: "transparent"

        WlrLayershell.namespace: "notification"
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.keyboardFocus: root.currentNotification?.hasInlineReply ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None
        exclusionMode: ExclusionMode.Normal

        anchors.top: true
        margins.top: 0
        implicitWidth: 448
        implicitHeight: toastSlot.implicitHeight + 56

        NumberAnimation {
            id: toastProgress
            target: countdown
            property: "fraction"
            from: 1
            to: 0
            duration: root.toastTimeout
            paused: running && (card.cardHovered || card.replyFocused)
            onFinished: root.toastShown = false
        }

        Item {
            id: toastSlot
            anchors.horizontalCenter: parent.horizontalCenter
            width: parent.width - 48
            implicitHeight: card.implicitHeight
            y: root.toastShown ? 16 : 0
            opacity: root.toastShown ? 1 : 0

            Behavior on opacity {
                Anim {}
            }
            Behavior on y {
                Anim {}
            }

            NotificationCard {
                id: card
                width: parent.width
                notification: root.currentNotification
                elevated: true
                onDismissed: root.toastShown = false
                onReplied: root.toastShown = false
                onActionInvoked: root.toastShown = false
            }

            Rectangle {
                id: countdown
                property real fraction: 1
                anchors {
                    bottom: card.bottom
                    left: card.left
                    bottomMargin: 5
                    leftMargin: 12
                }
                width: (card.width - 24) * fraction
                height: 2
                radius: Theme.pill(height)
                color: card.critical ? Theme.colors.error : Theme.colors.accent
                opacity: 0.6
            }
        }
    }
}
