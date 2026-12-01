import QtQuick
import QtQuick.Shapes
import Quickshell
import Quickshell.Wayland
import qs.data
import qs.services

LazyLoader {
    active: Screenshot.editing !== ""

    PanelWindow {
        id: win

        readonly property string path: Screenshot.editing
        property ShellScreen target
        Component.onCompleted: target = Screenshot.focusedScreen()

        property string tool: "arrow"
        property int colourIndex: 0
        readonly property list<color> colours: [
            Theme.colors.red,
            Theme.colors.yellow,
            Theme.colors.green,
            Theme.colors.blue,
            Theme.colors.mauve,
            Theme.colors.text,
            Theme.colors.base
        ]
        readonly property color colour: colours[colourIndex]

        property var shapes: []
        property var undone: []
        property var draft: null
        property var typing: null
        readonly property bool pixelating: draft?.type === "pixelate" || shapes.some(s => s.type === "pixelate")

        readonly property real stroke: Math.max(3, Math.round(canvas.width / 400))
        readonly property real textSize: Math.max(16, Math.round(canvas.width / 60))
        readonly property real block: Math.max(8, Math.round(canvas.width / 120))

        readonly property var tools: [
            { key: "arrow", hint: "A", icon: "go-up-symbolic", rotation: 45 },
            { key: "rect", hint: "R", icon: "checkbox-symbolic" },
            { key: "pen", hint: "P", icon: "document-edit-symbolic" },
            { key: "text", hint: "T", icon: "insert-text-symbolic" },
            { key: "pixelate", hint: "H", icon: "view-conceal-symbolic" }
        ]

        screen: target ?? Quickshell.screens[0]
        color: Qt.rgba(0, 0, 0, 0.6)

        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.namespace: "screenshot-editor"
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
        exclusionMode: ExclusionMode.Ignore
        anchors {
            top: true
            bottom: true
            left: true
            right: true
        }

        function commit(shape: var): void {
            shapes = shapes.concat([shape]);
            undone = [];
        }

        function undo(): void {
            if (shapes.length === 0)
                return;
            undone = undone.concat([shapes[shapes.length - 1]]);
            shapes = shapes.slice(0, -1);
        }

        function redo(): void {
            if (undone.length === 0)
                return;
            shapes = shapes.concat([undone[undone.length - 1]]);
            undone = undone.slice(0, -1);
        }

        function finishTyping(): void {
            if (typing && textInput.text.trim() !== "")
                commit({
                    type: "text",
                    x: typing.x,
                    y: typing.y,
                    text: textInput.text,
                    colour: colour,
                    size: textSize
                });
            typing = null;
        }

        function copy(): void {
            finishTyping();
            canvas.grabToImage(result => {
                if (result?.saveToFile(path))
                    return Screenshot.editorClosed(true);
                Screenshot.editorClosed(false);
                Screenshot.fail("Could not save the edited capture");
            }, Qt.size(canvas.width, canvas.height));
        }

        function box(s: var): rect {
            return Qt.rect(Math.min(s.x1, s.x2), Math.min(s.y1, s.y2), Math.abs(s.x2 - s.x1), Math.abs(s.y2 - s.y1));
        }

        Item {
            id: stage
            anchors {
                fill: parent
                margins: 48
                bottomMargin: toolbar.height + 80
            }
        }

        Item {
            id: frame
            readonly property real fit: canvas.width > 0
                ? Math.min(1 / (win.target?.devicePixelRatio ?? 1), stage.width / canvas.width, stage.height / canvas.height)
                : 1
            width: canvas.width * fit
            height: canvas.height * fit
            x: stage.x + (stage.width - width) / 2
            y: stage.y + (stage.height - height) / 2

            Item {
                id: canvas
                width: img.implicitWidth
                height: img.implicitHeight
                scale: frame.fit
                transformOrigin: Item.TopLeft

                Image {
                    id: img
                    source: "file://" + win.path
                    cache: false
                }

                Item {
                    opacity: 0
                    Image {
                        id: coarse
                        width: canvas.width
                        height: canvas.height
                        source: win.pixelating ? img.source : ""
                        sourceSize: Qt.size(Math.max(1, Math.round(canvas.width / win.block)), Math.max(1, Math.round(canvas.height / win.block)))
                        smooth: false
                        cache: false
                    }
                }

                Repeater {
                    model: win.shapes
                    Annotation {
                        required property var modelData
                        shape: modelData
                    }
                }

                Annotation {
                    shape: win.draft
                    visible: win.draft !== null
                }

                TextInput {
                    id: textInput
                    visible: win.typing !== null
                    x: win.typing?.x ?? 0
                    y: win.typing?.y ?? 0
                    focus: visible
                    color: win.colour
                    font.family: Theme.fonts.sans
                    font.weight: Font.DemiBold
                    font.pixelSize: win.textSize
                    cursorVisible: visible
                    onVisibleChanged: if (visible) {
                        text = "";
                        forceActiveFocus();
                    } else {
                        keys.forceActiveFocus();
                    }
                    Keys.onReturnPressed: win.finishTyping()
                    Keys.onEscapePressed: win.typing = null
                }
            }

            Rectangle {
                anchors.fill: parent
                anchors.margins: -1
                color: "transparent"
                border.color: Theme.colors.borderStrong
                border.width: 1
            }

            MouseArea {
                anchors.fill: parent
                cursorShape: win.tool === "text" ? Qt.IBeamCursor : Qt.CrossCursor

                function at(mouse: var): point {
                    return Qt.point(Math.round(mouse.x / frame.fit), Math.round(mouse.y / frame.fit));
                }

                onPressed: mouse => {
                    const p = at(mouse);
                    win.finishTyping();
                    if (win.tool === "text") {
                        win.typing = { x: p.x, y: p.y - win.textSize / 2 };
                        return;
                    }
                    win.draft = win.tool === "pen"
                        ? { type: "pen", points: [p], colour: win.colour, width: win.stroke }
                        : { type: win.tool, x1: p.x, y1: p.y, x2: p.x, y2: p.y, colour: win.colour, width: win.stroke };
                }
                onPositionChanged: mouse => {
                    if (!win.draft)
                        return;
                    const p = at(mouse);
                    win.draft = win.draft.type === "pen"
                        ? Object.assign({}, win.draft, { points: win.draft.points.concat([p]) })
                        : Object.assign({}, win.draft, { x2: p.x, y2: p.y });
                }
                onReleased: {
                    const d = win.draft;
                    win.draft = null;
                    if (!d)
                        return;
                    const big = d.type === "pen" ? d.points.length > 1 : Math.hypot(d.x2 - d.x1, d.y2 - d.y1) > 4;
                    if (big)
                        win.commit(d);
                }
            }
        }

        component Annotation: Loader {
            id: a
            property var shape: null
            readonly property rect b: shape && shape.type !== "pen" ? win.box(shape) : Qt.rect(0, 0, 0, 0)
            sourceComponent: ({
                pen: stroke,
                arrow: stroke,
                rect: frameBox,
                pixelate: pixelBox,
                text: label
            })[shape?.type] ?? null

            Component {
                id: stroke
                Shape {
                    preferredRendererType: a.shape.type === "arrow" ? Shape.CurveRenderer : Shape.GeometryRenderer
                    ShapePath {
                        strokeColor: a.shape.colour
                        strokeWidth: a.shape.width
                        fillColor: "transparent"
                        capStyle: ShapePath.RoundCap
                        joinStyle: ShapePath.RoundJoin
                        PathPolyline {
                            path: {
                                const s = a.shape;
                                if (s.type === "pen")
                                    return s.points;
                                const angle = Math.atan2(s.y2 - s.y1, s.x2 - s.x1);
                                const len = Math.max(18, s.width * 7);
                                const wing = d => Qt.point(s.x2 - len * Math.cos(angle + d), s.y2 - len * Math.sin(angle + d));
                                return [Qt.point(s.x1, s.y1), Qt.point(s.x2, s.y2), wing(0.5), Qt.point(s.x2, s.y2), wing(-0.5)];
                            }
                        }
                    }
                }
            }

            Component {
                id: frameBox
                Rectangle {
                    x: a.b.x
                    y: a.b.y
                    width: a.b.width
                    height: a.b.height
                    color: "transparent"
                    border.color: a.shape.colour
                    border.width: a.shape.width
                }
            }

            Component {
                id: pixelBox
                ShaderEffectSource {
                    x: a.b.x
                    y: a.b.y
                    width: a.b.width
                    height: a.b.height
                    sourceItem: coarse
                    sourceRect: a.b
                    smooth: false
                }
            }

            Component {
                id: label
                Text {
                    x: a.shape.x
                    y: a.shape.y
                    text: a.shape.text
                    color: a.shape.colour
                    font.family: Theme.fonts.sans
                    font.weight: Font.DemiBold
                    font.pixelSize: a.shape.size
                }
            }
        }

        component ToolBtn: MouseArea {
            id: btn
            property string icon: ""
            property real iconRotation: 0
            property string label: ""
            property string hint: ""
            property bool active: false
            hoverEnabled: true
            implicitWidth: row.implicitWidth + 24
            implicitHeight: 36

            Rectangle {
                anchors.fill: parent
                radius: Theme.innerRadius
                color: btn.active
                    ? (btn.label !== "" ? Theme.colors.accent : Theme.colors.surfaceRaised)
                    : (btn.containsMouse ? Theme.colors.surfaceRaised : "transparent")
            }

            Row {
                id: row
                anchors.centerIn: parent
                spacing: 6

                Image {
                    visible: btn.icon !== ""
                    anchors.verticalCenter: parent.verticalCenter
                    width: 16
                    height: 16
                    sourceSize: Qt.size(16, 16)
                    source: btn.icon !== "" ? "image://icon/" + btn.icon : ""
                    rotation: btn.iconRotation
                }

                Text {
                    visible: btn.label !== ""
                    anchors.verticalCenter: parent.verticalCenter
                    text: btn.label
                    color: btn.active ? Theme.colors.textOnAccent : Theme.colors.text
                    font.family: Theme.fonts.sans
                    font.weight: Font.DemiBold
                    font.pixelSize: 13
                }

                Text {
                    visible: btn.hint !== ""
                    anchors.verticalCenter: parent.verticalCenter
                    text: btn.hint
                    color: btn.active && btn.label !== "" ? Theme.colors.textOnAccent : Theme.colors.textSubtle
                    font.family: Theme.fonts.mono
                    font.pixelSize: 11
                }
            }
        }

        component Sep: Rectangle {
            anchors.verticalCenter: parent.verticalCenter
            width: 1
            height: 20
            color: Theme.colors.border
        }

        Rectangle {
            id: toolbar
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.bottom: parent.bottom
            anchors.bottomMargin: 48
            height: 44
            width: barRow.implicitWidth + 12
            radius: Theme.cardRadius
            color: Theme.colors.surface
            border.width: 1
            border.color: Theme.colors.border

            Row {
                id: barRow
                anchors.centerIn: parent
                spacing: 4

                Repeater {
                    model: win.tools
                    ToolBtn {
                        required property var modelData
                        icon: modelData.icon
                        iconRotation: modelData.rotation ?? 0
                        hint: modelData.hint
                        active: win.tool === modelData.key
                        onClicked: win.tool = modelData.key
                    }
                }

                Sep {}

                Repeater {
                    model: win.colours

                    MouseArea {
                        id: swatch
                        required property color modelData
                        required property int index
                        readonly property bool current: win.colourIndex === index
                        hoverEnabled: true
                        anchors.verticalCenter: parent.verticalCenter
                        implicitWidth: 28
                        implicitHeight: 36
                        onClicked: win.colourIndex = index

                        Rectangle {
                            anchors.centerIn: parent
                            width: swatch.current ? 20 : swatch.containsMouse ? 18 : 14
                            height: width
                            radius: Theme.pill(width)
                            color: swatch.modelData
                            border.width: swatch.current ? 2 : 1
                            border.color: swatch.current ? Theme.colors.text : Theme.colors.borderStrong
                            Behavior on width {
                                NumberAnimation {
                                    duration: Theme.animFast
                                }
                            }
                        }
                    }
                }

                Sep {}

                ToolBtn {
                    icon: "edit-undo-symbolic"
                    enabled: win.shapes.length > 0
                    opacity: enabled ? 1.0 : 0.4
                    onClicked: win.undo()
                }

                ToolBtn {
                    icon: "edit-redo-symbolic"
                    enabled: win.undone.length > 0
                    opacity: enabled ? 1.0 : 0.4
                    onClicked: win.redo()
                }

                Sep {}

                ToolBtn {
                    icon: "edit-copy-symbolic"
                    label: "Copy"
                    hint: "↵"
                    active: true
                    onClicked: win.copy()
                }

                ToolBtn {
                    icon: "window-close-symbolic"
                    onClicked: Screenshot.editorClosed(false)
                }
            }
        }

        Item {
            id: keys
            focus: win.typing === null

            Keys.onPressed: event => {
                const ctrl = event.modifiers & Qt.ControlModifier;
                const shift = event.modifiers & Qt.ShiftModifier;
                if (ctrl && event.key === Qt.Key_Z)
                    shift ? win.redo() : win.undo();
                else if (ctrl && event.key === Qt.Key_Y)
                    win.redo();
                else if (ctrl && event.key === Qt.Key_C)
                    win.copy();
                else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter)
                    win.copy();
                else if (event.key === Qt.Key_Escape)
                    Screenshot.editorClosed(false);
                else if (event.key >= Qt.Key_1 && event.key < Qt.Key_1 + win.colours.length)
                    win.colourIndex = event.key - Qt.Key_1;
                else {
                    const t = win.tools.find(t => t.hint === event.text.toUpperCase());
                    if (!t)
                        return;
                    win.tool = t.key;
                }
                event.accepted = true;
            }
        }
    }
}
