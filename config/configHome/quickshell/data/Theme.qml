pragma Singleton

import QtQuick
import Quickshell
import qs.data

Singleton {
    id: root

    readonly property bool light: (Settings.theme ?? "dark") === "light"
    readonly property int rounding: Settings.rounding ?? 10
    readonly property real animSpeed: Settings.animation_speed ?? 1.0

    readonly property QtObject colors: QtObject {
        readonly property var dark: ({
                base: "#24273a",
                surface: "#1e2030",
                surfaceRaised: "#363a4f",
                overlay: "#494d64",
                border: "#5b6078",
                borderStrong: "#6e738d",
                text: "#cad3f5",
                textMuted: "#b8c0e0",
                textSubtle: "#a5adcb",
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

        readonly property var frappe: ({
                base: "#303446",
                surface: "#292c3c",
                surfaceRaised: "#414559",
                overlay: "#51576d",
                border: "#626880",
                borderStrong: "#737994",
                text: "#c6d0f5",
                textMuted: "#b5bfe2",
                textSubtle: "#a5adce",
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

        readonly property var p: root.light ? frappe : dark

        readonly property color base: p.base
        readonly property color surface: p.surface
        readonly property color surfaceRaised: p.surfaceRaised
        readonly property color overlay: p.overlay

        readonly property color border: p.border
        readonly property color borderStrong: p.borderStrong

        readonly property color text: p.text
        readonly property color textMuted: p.textMuted
        readonly property color textSubtle: p.textSubtle
        readonly property color textOnAccent: p.textOnAccent

        readonly property color rosewater: p.rosewater
        readonly property color flamingo: p.flamingo
        readonly property color pink: p.pink
        readonly property color mauve: p.mauve
        readonly property color red: p.red
        readonly property color maroon: p.maroon
        readonly property color peach: p.peach
        readonly property color yellow: p.yellow
        readonly property color green: p.green
        readonly property color teal: p.teal
        readonly property color sky: p.sky
        readonly property color sapphire: p.sapphire
        readonly property color blue: p.blue
        readonly property color lavender: p.lavender

        readonly property list<color> pops: [pink, sky, green, yellow, peach, blue, mauve, teal, red, lavender]

        readonly property color accent: ({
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
            })[Settings.accent ?? "blue"] ?? blue
        readonly property color accentSoft: Qt.rgba(accent.r, accent.g, accent.b, 0.14)

        readonly property color error: red
        readonly property color success: green
        readonly property color scrim: p.scrim
    }

    readonly property QtObject fonts: QtObject {
        readonly property string sans: "Josefin Sans"
        readonly property string mono: "JetBrainsMono Nerd Font"
        readonly property string serif: "Fraunces"
    }

    readonly property int radiusLg: Math.round(rounding * 1.5)
    readonly property int radiusMd: rounding
    readonly property int radiusSm: rounding
    readonly property int radiusXs: Math.ceil(rounding / 2)

    readonly property int cardThickness: 44
    readonly property int cardGap: 4
    readonly property int cardRadius: rounding > 0 ? Math.round(rounding * 1.4) : 0
    readonly property int innerRadius: Math.max(0, cardRadius - 5)
    readonly property int sheetRadius: cardRadius > 0 ? cardRadius + 4 : 0

    function pill(size: real): real {
        return Math.min(size / 2, rounding);
    }

    readonly property int animFast: Math.round(120 * animSpeed)
    readonly property int animNormal: Math.round(280 * animSpeed)
    readonly property list<real> curve: [0.2, 0, 0, 1, 1, 1]
}
