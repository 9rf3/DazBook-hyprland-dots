import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import "theme.js" as Theme
import "settings.js" as Settings

ColumnLayout {
    id: root

    signal closeRequested()

    Layout.fillWidth: true
    spacing: 12

    property int brightness: 0
    property string device: ""
    property bool available: true
    property bool reading: false
    property bool adjusting: false
    property bool writePending: false
    property int lastWritten: -1

    function refresh() {
        if (reading || readBrightness.running || adjusting || writePending || writeBrightness.running)
            return;
        reading = true;
        readBrightness.running = true;
    }

    Process {
        id: readBrightness
        command: ["brightnessctl", "-m"]
        running: false

        stdout: StdioCollector {
            onStreamFinished: {
                const fields = text.trim().split(",");
                if (fields.length >= 4) {
                    const parsed = parseInt(fields[3].replace("%", ""));
                    if (!isNaN(parsed)) {
                        root.brightness = parsed;
                        root.device = fields[0];
                        root.available = true;
                    }
                }
                root.reading = false;
            }
        }

        onExited: exitCode => {
            root.reading = false;
            if (exitCode !== 0)
                root.available = false;
        }
    }

    Process {
        id: writeBrightness
        command: ["brightnessctl", "set", root.brightness + "%"]
        running: false

        onExited: exitCode => {
            root.writePending = false;
            if (exitCode !== 0) {
                root.available = false;
                return;
            }
            if (root.adjusting && root.lastWritten !== root.brightness)
                writeTimer.restart();
            else if (!root.adjusting)
                root.refresh();
        }
    }

    Timer {
        interval: Settings.settings.brightness.refreshInterval
        running: true
        repeat: true
        onTriggered: root.refresh()
    }

    Timer {
        id: writeTimer
        interval: 90
        repeat: false

        onTriggered: {
            if (writeBrightness.running) {
                writeTimer.restart();
                return;
            }
            root.lastWritten = root.brightness;
            root.writePending = true;
            writeBrightness.command = ["brightnessctl", "set", root.brightness + "%"];
            writeBrightness.running = true;
        }
    }

    Component.onCompleted: root.refresh()

    PanelHeader {
        icon: "󰃠"
        iconColor: root.available ? Theme.colors.accentText : Theme.colors.muted
        title: "Brightness"
        subtitle: root.available ? (root.device.length > 0 ? root.device : "Display") : "Unavailable"

        onCloseRequested: root.closeRequested()
    }

    Divider {}

    RowLayout {
        Layout.fillWidth: true

        UiLabel {
            Layout.fillWidth: true
            text: "Display"
            color: Theme.colors.muted
            font.pixelSize: 11
            font.weight: 600
        }

        UiLabel {
            text: root.available ? root.brightness + "%" : "—"
            font.pixelSize: 12
            font.weight: 700
        }
    }

    StyledSlider {
        id: brightnessSlider
        Layout.fillWidth: true
        from: 1
        to: 100
        stepSize: 1
        enabled: root.available

        onMoved: {
            root.brightness = Math.round(value);
            root.adjusting = true;
            writeTimer.restart();
        }

        onPressedChanged: {
            if (!pressed) {
                root.adjusting = false;
                if (!root.writePending)
                    root.refresh();
            }
        }
    }

    Binding {
        target: brightnessSlider
        property: "value"
        value: root.brightness
        when: !brightnessSlider.pressed && !root.writePending
        restoreMode: Binding.RestoreNone
    }
}
