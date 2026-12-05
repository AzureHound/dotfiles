pragma Singleton

import QtQuick
import Quickshell

Singleton {
    id: root

    property Colors colors: Colors {}
    property Fonts fonts: Fonts {}

    component Colors: QtObject {
        readonly property bool light: Settings.appearance.theme === "light"
        readonly property var t: light ? latte : dark

        // catppuccin macchiato
        readonly property var dark: ({
                base: "#24273a",
                surface: "#1e2030",
                surfaceRaised: "#181926",
                overlay: "#363a4f",
                border: "#494d64",
                borderStrong: "#5b6078",
                text: "#cad3f5",
                textMuted: "#b8c0e0",
                textSubtle: "#6e738d",
                textOnAccent: "#181926",
                rosewater: "#f4dbd6",
                flamingo: "#f0c6c6",
                pink: "#f5bde6",
                mauve: "#c6a0f6",
                red: "#ed8796",
                maroon: "#ee99a0",
                peach: "#f5a97f",
                yellow: "#eed49f",
                green: "#a6da95",
                teal: "#8bd5ca",
                sky: "#91d7e3",
                sapphire: "#7dc4e4",
                blue: "#8aadf4",
                lavender: "#b7bdf8",
                scrim: "#b0181926"
            })

        // catppuccin frappe
        readonly property var latte: ({
                base: "#303446",
                surface: "#292c3c",
                surfaceRaised: "#232634",
                overlay: "#414559",
                border: "#51576d",
                borderStrong: "#626880",
                text: "#c6d0f5",
                textMuted: "#b5bfe2",
                textSubtle: "#737994",
                textOnAccent: "#232634",
                rosewater: "#f2d5cf",
                flamingo: "#eebebe",
                pink: "#f4b8e4",
                mauve: "#ca9ee6",
                red: "#e78284",
                maroon: "#ea999c",
                peach: "#ef9f76",
                yellow: "#e5c890",
                green: "#a6d189",
                teal: "#81c8be",
                sky: "#99d1db",
                sapphire: "#85c1dc",
                blue: "#8caaee",
                lavender: "#babbf1",
                scrim: "#b0232634"
            })

        property color base: t.base
        property color surface: t.surface
        property color surfaceRaised: t.surfaceRaised
        property color overlay: t.overlay

        property color border: t.border
        property color borderStrong: t.borderStrong

        property color text: t.text
        property color textMuted: t.textMuted
        property color textSubtle: t.textSubtle

        property color rosewater: t.rosewater
        property color flamingo: t.flamingo
        property color pink: t.pink
        property color mauve: t.mauve
        property color red: t.red
        property color maroon: t.maroon
        property color peach: t.peach
        property color yellow: t.yellow
        property color green: t.green
        property color teal: t.teal
        property color sky: t.sky
        property color sapphire: t.sapphire
        property color blue: t.blue
        property color lavender: t.lavender

        property list<color> pops: [pink, sky, green, yellow, peach, blue, mauve, teal, red, lavender]

        property color accent: ({
                rosewater,
                flamingo,
                pink,
                mauve,
                red,
                maroon,
                peach,
                yellow,
                green,
                teal,
                sky,
                sapphire,
                blue,
                lavender
            })[Settings.appearance.accent] ?? pink
        property color textOnAccent: t.textOnAccent
        property color accentSoft: Utils.withAlpha(accent, 0.14)

        property color error: red
        property color success: green

        property color scrim: t.scrim
    }

    component Fonts: QtObject {
        property string sans: "Josefin Sans"
        property string mono: "JetBrainsMono Nerd Font"
        property string serif: "Maple Mono"
    }

    readonly property int _r: Settings.appearance.rounding
    property int rounding: Math.round(_r * 1.5)
    property int radiusMd: _r
    property int radiusSm: _r
    property int radiusXs: Math.ceil(_r / 2)
    property int radiusRound: _r

    readonly property int cardThickness: 44
    readonly property int cardGap: 4
    // cards are a step rounder than the controls inside them
    readonly property int cardRadius: _r > 0 ? Math.round(_r * 1.4) : 0
    // controls sitting inside a bar card, concentric with its corners
    readonly property int innerRadius: Math.max(0, cardRadius - 5)
    // floating popups (sheet, toasts, launcher) are a step rounder again
    readonly property int sheetRadius: cardRadius > 0 ? cardRadius + 4 : 0

    // radius for a thin bar, dot or pill: fully round ends, capped by the rounding setting
    function pill(size: real): real {
        return Math.min(size / 2, _r);
    }

    readonly property real _speed: Settings.appearance.animations ? Settings.appearance.animation_speed : 0
    property int animFast: 120 * _speed
    property int animNormal: 280 * _speed
    // emphasised ease: quick start, long soft landing
    readonly property list<real> curve: [0.2, 0, 0, 1, 1, 1]
}
