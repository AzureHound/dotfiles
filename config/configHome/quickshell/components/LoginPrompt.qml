import QtQuick
import QtQuick.Layouts
import QtQuick.Effects
import Quickshell.Widgets
import qs.data

// The lock screen and greeter's centre: clock, avatar, name and the password
// sigil. The owner keeps the typed text: `edited` reports each change, to be
// fed back through `buffer`; enter emits `submitted`.
ColumnLayout {
    id: root

    property string buffer: ""
    property bool busy: false
    property bool failed: false
    property string message: ""
    property string hint: "Type to unlock"
    // shown between the input and the message line
    default property alias extras: extrasSlot.data

    signal edited(text: string)
    signal submitted

    spacing: 18

    opacity: 0
    Component.onCompleted: opacity = 1
    Behavior on opacity {
        NumberAnimation {
            duration: Theme.animNormal * 2
        }
    }

    ColumnLayout {
        Layout.alignment: Qt.AlignHCenter
        Layout.bottomMargin: 144
        spacing: 0

        RowLayout {
            Layout.alignment: Qt.AlignHCenter
            spacing: 14

            StyledText {
                text: Time.hours
                font.family: Theme.fonts.mono
                font.pixelSize: 120
            }
            StyledText {
                text: Time.minutes
                font.family: Theme.fonts.mono
                font.italic: true
                font.pixelSize: 120
                color: Theme.colors.textMuted
                opacity: 0.75
            }
        }

        // StyledText {
        //     Layout.alignment: Qt.AlignHCenter
        //     text: Time.longDate + (Time.period ? ` · ${Time.period}` : "")
        //     color: Theme.colors.textMuted
        //     font.pixelSize: 16
        // }
    }

    Item {
        implicitHeight: 24
    }

    Item {
        Layout.alignment: Qt.AlignHCenter
        implicitWidth: 124
        implicitHeight: 124

        MultiEffect {
            anchors.fill: avatarFrame
            source: avatarFrame
            shadowEnabled: true
            shadowColor: Qt.rgba(0, 0, 0, 0.35)
            shadowBlur: 0.4
            shadowVerticalOffset: 4
            shadowHorizontalOffset: 0
        }

        ClippingWrapperRectangle {
            id: avatarFrame
            anchors.fill: parent
            radius: width / 2
            color: "transparent"
            border.color: root.failed ? Theme.colors.red : Theme.colors.accent
            border.width: 2

            Image {
                source: Settings.profilePicture
                fillMode: Image.PreserveAspectCrop
                asynchronous: true
                mipmap: true
                sourceSize: Qt.size(248, 248)
            }
        }
    }

    StyledText {
        Layout.alignment: Qt.AlignHCenter
        text: Settings.general.username
        font.pixelSize: 15
        font.weight: Font.DemiBold
    }

    ColumnLayout {
        id: extrasSlot
        Layout.alignment: Qt.AlignHCenter
        Layout.topMargin: implicitHeight > 0 ? 12 : 0
        // never hidden (a hidden parent hides its children too, so it could not
        // tell when they want to show); when empty, give back its layout gap
        Layout.bottomMargin: implicitHeight > 0 ? 0 : -root.spacing
        spacing: root.spacing
    }

    Item {
        Layout.alignment: Qt.AlignHCenter
        Layout.topMargin: 84
        implicitWidth: sigil.implicitWidth * 1.4
        implicitHeight: 42

        LockSigil {
            id: sigil
            anchors.centerIn: parent
            scale: 1.4
            count: Math.min(root.buffer.length, 17)
            failed: root.failed
        }
    }

    // where the sigil will grow, until there's something to show
    // StyledText {
    //     Layout.alignment: Qt.AlignHCenter
    //     visible: root.buffer === "" || root.busy
    //     text: root.busy ? "Checking…" : root.hint
    //     color: Theme.colors.textMuted
    //     font.pixelSize: 13
    // }

    // the sigil is the only visible input: this field just holds focus and
    // the typed text, at zero size and opacity; enter submits
    InputField {
        id: field
        Layout.alignment: Qt.AlignHCenter
        Layout.preferredHeight: 0
        implicitWidth: 300
        opacity: 0
        password: true
        revealable: false
        error: root.failed
        enabled: !root.busy
        text: root.buffer
        onTextChanged: {
            if (text !== root.buffer)
                root.edited(text);
        }
        onAccepted: if (root.buffer !== "" && !root.busy)
            root.submitted()
        onEscaped: root.edited("")
        Component.onCompleted: takeFocus()

        Connections {
            target: root
            function onFailedChanged() {
                if (root.failed)
                    field.takeFocus();
            }
        }
    }

    StyledText {
        Layout.alignment: Qt.AlignHCenter
        Layout.preferredHeight: 16
        Layout.topMargin: 36
        text: root.message
        color: root.failed ? Theme.colors.red : Theme.colors.textMuted
        font.pixelSize: 12
    }
}
