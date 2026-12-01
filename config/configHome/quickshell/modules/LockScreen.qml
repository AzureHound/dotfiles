import QtQuick
import QtQuick.Layouts
import QtQuick.Effects
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Services.Pam
import Quickshell.Services.Mpris
import Quickshell.Services.Notifications
import qs.data
import qs.services

Scope {
    id: root

    property bool locked: false
    property string buffer: ""
    property string message: ""
    property bool failed: false
    readonly property bool busy: pam.active
    property bool hasOwnPamConfig: false

    IpcHandler {
        target: "lockscreen"
        function lock(): void {
            root.buffer = "";
            root.message = "";
            root.failed = false;
            root.locked = true;
        }
    }

    FileView {
        path: "/etc/pam.d/quickshell"
        printErrors: false
        onLoaded: root.hasOwnPamConfig = true
        onLoadFailed: root.hasOwnPamConfig = false
    }

    NotificationServer {
        id: notiServer
        keepOnReload: true
    }

    function submit(): void {
        if (buffer === "" || pam.active)
            return;
        message = "";
        failed = false;
        pam.start();
    }

    PamContext {
        id: pam
        config: root.hasOwnPamConfig ? "quickshell" : "login"

        onPamMessage: {
            if (responseRequired)
                respond(root.buffer);
            else if (messageIsError)
                root.message = message;
        }

        onCompleted: result => {
            root.buffer = "";
            if (result === PamResult.Success) {
                root.locked = false;
            } else {
                root.failed = true;
                root.message = "Wrong password";
            }
        }

        onError: error => {
            root.buffer = "";
            root.failed = true;
            root.message = PamError.toString(error);
        }
    }

    WlSessionLock {
        id: lock
        locked: root.locked

        WlSessionLockSurface {
            id: surface
            color: Theme.colors.base

            Image {
                id: wallpaper
                anchors.fill: parent
                source: {
                    const p = Settings.wallpaper;
                    if (!p || Wallpaper.isVideo(p))
                        return "";
                    return p.startsWith("file://") ? p : "file://" + p;
                }
                fillMode: Image.PreserveAspectCrop
                asynchronous: true
                cache: false
                visible: false
            }

            MultiEffect {
                anchors.fill: parent
                source: wallpaper
                visible: wallpaper.status === Image.Ready
                blurEnabled: true
                blur: 1.0
                blurMax: 64
                brightness: -0.35
                saturation: -0.2
            }

            Rectangle {
                anchors.fill: parent
                color: Qt.rgba(0, 0, 0, 0.35)
            }

            ColumnLayout {
                anchors.centerIn: parent
                spacing: 16

                Text {
                    Layout.alignment: Qt.AlignHCenter
                    text: Qt.formatTime(clockTimer.now, "HH:mm")
                    color: Theme.colors.text
                    font.family: Theme.fonts.mono
                    font.weight: Font.Bold
                    font.pixelSize: 64
                }

                Text {
                    Layout.alignment: Qt.AlignHCenter
                    text: Qt.formatDate(clockTimer.now, "dddd, MMMM d")
                    color: Theme.colors.textMuted
                    font.family: Theme.fonts.sans
                    font.pixelSize: 15
                }

                Rectangle {
                    Layout.alignment: Qt.AlignHCenter
                    Layout.topMargin: 8
                    width: 280
                    height: 44
                    radius: Theme.cardRadius
                    color: Theme.colors.surface
                    border.width: 1
                    border.color: root.failed ? Theme.colors.error : Theme.colors.borderStrong

                    RowLayout {
                        anchors {
                            fill: parent
                            leftMargin: 14
                            rightMargin: 10
                        }
                        spacing: 8

                        TextInput {
                            id: passInput
                            Layout.fillWidth: true
                            focus: true
                            echoMode: TextInput.Password
                            passwordCharacter: "•"
                            color: Theme.colors.text
                            font.family: Theme.fonts.mono
                            font.pixelSize: 15
                            cursorVisible: false
                            enabled: !root.busy
                            text: root.buffer
                            onTextEdited: {
                                root.buffer = text;
                                if (text !== "")
                                    root.failed = false;
                            }
                            Keys.onReturnPressed: root.submit()
                            Keys.onEnterPressed: root.submit()

                            Text {
                                anchors.verticalCenter: parent.verticalCenter
                                text: root.busy ? "Verifying..." : "Password"
                                color: Theme.colors.textSubtle
                                font.family: Theme.fonts.sans
                                font.pixelSize: 13
                                visible: passInput.text === ""
                            }
                        }

                        MouseArea {
                            implicitWidth: 28
                            implicitHeight: 28
                            enabled: !root.busy && root.buffer !== ""
                            onClicked: root.submit()

                            Image {
                                anchors.centerIn: parent
                                width: 16
                                height: 16
                                sourceSize: Qt.size(16, 16)
                                source: "image://icon/go-next-symbolic"
                                opacity: parent.enabled ? 1.0 : 0.4
                            }
                        }
                    }
                }

                Text {
                    Layout.alignment: Qt.AlignHCenter
                    visible: root.message !== ""
                    text: root.message
                    color: Theme.colors.error
                    font.family: Theme.fonts.sans
                    font.pixelSize: 12
                }

                Rectangle {
                    readonly property int count: notiServer.trackedNotifications.values.length
                    Layout.alignment: Qt.AlignHCenter
                    visible: count > 0
                    implicitWidth: countRow.implicitWidth + 20
                    implicitHeight: 28
                    radius: Theme.radiusSm
                    color: Qt.rgba(0, 0, 0, 0.5)
                    border.width: 1
                    border.color: Theme.colors.border

                    RowLayout {
                        id: countRow
                        anchors.centerIn: parent
                        spacing: 8

                        Image {
                            width: 13
                            height: 13
                            sourceSize: Qt.size(13, 13)
                            source: "image://icon/preferences-system-notifications-symbolic"
                        }

                        Text {
                            text: parent.parent.count === 1 ? "1 notification" : `${parent.parent.count} notifications`
                            color: Theme.colors.text
                            font.family: Theme.fonts.sans
                            font.pixelSize: 12
                        }
                    }
                }
            }

            Rectangle {
                readonly property var player: Mpris.players.values.length > 0 ? Mpris.players.values[0] : null
                anchors {
                    horizontalCenter: parent.horizontalCenter
                    bottom: parent.bottom
                    bottomMargin: 40
                }
                visible: player !== null && player.trackTitle !== ""
                implicitWidth: mediaRow.implicitWidth + 24
                implicitHeight: 44
                radius: Theme.radiusSm
                color: Qt.rgba(0, 0, 0, 0.5)
                border.width: 1
                border.color: Theme.colors.border

                RowLayout {
                    id: mediaRow
                    anchors.centerIn: parent
                    spacing: 12

                    Text {
                        Layout.maximumWidth: 320
                        elide: Text.ElideRight
                        text: `${parent.parent.player?.trackTitle ?? ""}${parent.parent.player?.trackArtist ? " — " + parent.parent.player.trackArtist : ""}`
                        color: Theme.colors.text
                        font.family: Theme.fonts.sans
                        font.pixelSize: 12
                    }

                    MouseArea {
                        implicitWidth: 24
                        implicitHeight: 24
                        enabled: parent.parent.player?.canGoPrevious ?? false
                        onClicked: parent.parent.player.previous()
                        Image {
                            anchors.centerIn: parent
                            width: 12
                            height: 12
                            sourceSize: Qt.size(12, 12)
                            source: "image://icon/media-skip-backward-symbolic"
                            opacity: parent.enabled ? 1.0 : 0.4
                        }
                    }

                    MouseArea {
                        implicitWidth: 24
                        implicitHeight: 24
                        onClicked: parent.parent.player.togglePlaying()
                        Image {
                            anchors.centerIn: parent
                            width: 14
                            height: 14
                            sourceSize: Qt.size(14, 14)
                            source: parent.parent.player?.isPlaying ? "image://icon/media-playback-pause-symbolic" : "image://icon/media-playback-start-symbolic"
                        }
                    }

                    MouseArea {
                        implicitWidth: 24
                        implicitHeight: 24
                        enabled: parent.parent.player?.canGoNext ?? false
                        onClicked: parent.parent.player.next()
                        Image {
                            anchors.centerIn: parent
                            width: 12
                            height: 12
                            sourceSize: Qt.size(12, 12)
                            source: "image://icon/media-skip-forward-symbolic"
                            opacity: parent.enabled ? 1.0 : 0.4
                        }
                    }
                }
            }
        }
    }

    Timer {
        id: clockTimer
        property date now: new Date()
        interval: 1000
        running: root.locked
        repeat: true
        onTriggered: now = new Date()
    }
}
