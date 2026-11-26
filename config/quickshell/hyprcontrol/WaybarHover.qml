import QtQuick
import Quickshell
import Quickshell.Wayland
import "theme.js" as Theme
import "settings.js" as Settings

// Transparent input surface sitting exactly on top of the three Waybar
// modules. All hover open/close decisions are made by shell.qml from the
// cursor position reported by waybar_geometry.py; this overlay only needs to
// forward clicks and draw the active underline.
PanelWindow {
    id: root

    property var rects: ({})
    property int barHeight: 33
    property int cursorX: -1
    property int cursorY: -1
    property string hoveredModule: ""

    signal clicked(string module)

    readonly property bool hasGeometry: {
        var names = ["bluetooth", "audio", "brightness", "wifi"];
        for (var i = 0; i < names.length; i++) {
            var r = rects[names[i]];
            if (r && r.w > 0 && r.h > 0)
                return true;
        }
        return false;
    }

    visible: hasGeometry && Settings.anyHover()
    color: "transparent"
    focusable: false
    aboveWindows: true

    anchors {
        top: true
        left: true
        right: true
    }

    // PanelWindow top anchoring starts below Waybar's exclusive zone, so move
    // the overlay back up over the actual bar.
    margins.top: -barHeight

    implicitHeight: barHeight
    exclusiveZone: 0

    // Keep the hover surface in the same layer as Waybar. The overlay layer is
    // placed below Waybar's top exclusive zone, which would put it at y=33.
    WlrLayershell.layer: WlrLayer.Top
    WlrLayershell.namespace: "hyprcontrol-hover"

    function rectFor(name) {
        var r = rects[name];
        return r && r.w > 0 ? r : { x: 0, y: 0, w: 0, h: 0 };
    }

    function moduleAt(x, y) {
        if (y < 0 || y >= barHeight)
            return "";
        var names = ["bluetooth", "audio", "brightness", "wifi"];
        for (var i = 0; i < names.length; i++) {
            var r = rectFor(names[i]);
            if (r.w > 0 && x >= r.x && x < r.x + r.w)
                return names[i];
        }
        return "";
    }

    MouseArea {
        anchors.fill: parent
        hoverEnabled: true
        acceptedButtons: Qt.LeftButton

        onClicked: {
            var m = root.moduleAt(mouse.x, mouse.y);
            if (m.length > 0)
                root.clicked(m);
        }
    }

    mask: Region {
        Region {
            x: root.rectFor("bluetooth").x
            y: 0
            width: root.rectFor("bluetooth").w
            height: root.barHeight
        }

        Region {
            x: root.rectFor("audio").x
            y: 0
            width: root.rectFor("audio").w
            height: root.barHeight
        }

        Region {
            x: root.rectFor("brightness").x
            y: 0
            width: root.rectFor("brightness").w
            height: root.barHeight
        }

        Region {
            x: root.rectFor("wifi").x
            y: 0
            width: root.rectFor("wifi").w
            height: root.barHeight
        }
    }

    Repeater {
        model: ["bluetooth", "audio", "brightness", "wifi"]

        delegate: Rectangle {
            required property string modelData

            readonly property var r: root.rectFor(modelData)

            x: r.x
            y: root.barHeight - 2
            width: r.w
            height: 2
            color: Theme.colors.accent
            visible: root.hoveredModule === modelData
        }
    }
}
