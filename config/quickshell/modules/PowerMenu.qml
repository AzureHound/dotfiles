import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Hyprland
import qs.data
import qs.components
import qs.services

LazyLoader {
    active: Surfaces.powerMenuOpen

    Modal {
        id: win
        namespace: "powermenu"
        surface: "powerMenu"

        readonly property var actions: [
            {
                id: "lock",
                label: "Lock",
                key: "1",
                icon: "system-lock-screen-symbolic",
                confirm: false
            },
            {
                id: "suspend",
                label: "Sleep",
                key: "2",
                icon: "weather-clear-night-symbolic",
                confirm: false
            },
            {
                id: "logout",
                label: "Log out",
                key: "3",
                icon: "system-log-out-symbolic",
                confirm: true
            },
            {
                id: "reboot",
                label: "Restart",
                key: "4",
                icon: "view-refresh-symbolic",
                confirm: true
            },
            {
                id: "poweroff",
                label: "Power off",
                key: "5",
                icon: "system-shutdown-symbolic",
                confirm: true
            },
        ]

        // starts on the action it was opened for, e.g. from the settings tiles
        property int current: Math.max(0, actions.findIndex(a => a.id === Surfaces.powerMenuAction))
        property string armed: ""

        function close(): void {
            Surfaces.close("powerMenu");
        }

        function run(action: var): void {
            if (action.confirm && armed !== action.id) {
                armed = action.id;
                return;
            }
            close();
            switch (action.id) {
            case "lock":
                Session.lock();
                break;
            case "suspend":
                Session.suspend();
                break;
            case "logout":
                Hyprland.dispatch("hl.dsp.exit()");
                break;
            case "reboot":
                System.power("Reboot");
                break;
            case "poweroff":
                System.power("PowerOff");
                break;
            }
        }

        Timer {
            running: win.armed !== ""
            interval: 3000
            onTriggered: win.armed = ""
        }

        ColumnLayout {
            id: content
            spacing: 24
            focus: true

            Keys.onLeftPressed: win.current = (win.current + win.actions.length - 1) % win.actions.length
            Keys.onRightPressed: win.current = (win.current + 1) % win.actions.length
            Keys.onTabPressed: win.current = (win.current + 1) % win.actions.length
            Keys.onReturnPressed: win.run(win.actions[win.current])
            Keys.onEnterPressed: win.run(win.actions[win.current])
            Keys.onSpacePressed: win.run(win.actions[win.current])
            Keys.onPressed: e => {
                const i = win.actions.findIndex(a => a.key === e.text.toUpperCase());
                if (i >= 0) {
                    win.current = i;
                    win.run(win.actions[i]);
                    e.accepted = true;
                }
            }

            ColumnLayout {
                Layout.alignment: Qt.AlignHCenter
                spacing: 4

                RowLayout {
                    Layout.alignment: Qt.AlignHCenter
                    spacing: 10

                    StyledText {
                        text: Time.hours
                        mono: true
                        font.pixelSize: 100
                    }
                    StyledText {
                        text: Time.minutes
                        mono: true
                        font.italic: true
                        font.pixelSize: 100
                        color: Theme.colors.textMuted
                        opacity: 0.75
                    }
                    StyledText {
                        visible: text !== ""
                        Layout.alignment: Qt.AlignBaseline
                        text: Time.period.toLowerCase()
                        mono: true
                        font.italic: true
                        font.pixelSize: 24
                        color: Theme.colors.accent
                    }
                }

                StyledText {
                    Layout.alignment: Qt.AlignHCenter
                    text: `${Settings.general.username} · ${Time.longDate}`
                    color: Theme.colors.textMuted
                    font.pixelSize: 16
                }
            }

            RowLayout {
                Layout.alignment: Qt.AlignHCenter
                spacing: 10

                Repeater {
                    model: win.actions

                    Clickable {
                        id: tile
                        onHoveredChanged: if (hovered)
                            win.current = index
                        onClicked: win.run(modelData)
                        required property var modelData
                        required property int index
                        readonly property bool selected: win.current === index
                        readonly property bool isArmed: win.armed === modelData.id

                        implicitWidth: 112
                        implicitHeight: 112
                        radius: Theme.radiusMd
                        color: isArmed ? Theme.colors.error : selected ? Theme.colors.accentSoft : Theme.colors.base
                        border.width: selected || isArmed ? 2 : 1
                        border.color: isArmed ? Theme.colors.error : selected ? Theme.colors.accent : Theme.colors.borderStrong

                        ColumnLayout {
                            anchors.centerIn: parent
                            spacing: 10

                            MyIcon {
                                Layout.alignment: Qt.AlignHCenter
                                icon: tile.modelData.icon
                                size: 28
                                color: tile.isArmed ? Theme.colors.textOnAccent : tile.selected ? Theme.colors.accent : Theme.colors.text
                            }

                            StyledText {
                                Layout.alignment: Qt.AlignHCenter
                                text: tile.isArmed ? "Sure?" : tile.modelData.label
                                font.pixelSize: 14
                                font.weight: Font.DemiBold
                                color: tile.isArmed ? Theme.colors.textOnAccent : Theme.colors.text
                            }
                        }
                    }
                }
            }

            Caption {
                Layout.alignment: Qt.AlignHCenter
                font.pixelSize: 13
                text: win.armed !== "" ? "Click again or press Enter to confirm" : "←/→ to choose · Enter to select · Esc to close"
            }
        }
    }
}
