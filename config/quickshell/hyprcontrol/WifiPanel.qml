import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import "theme.js" as Theme

ColumnLayout {
    id: root

    signal closeRequested()

    Layout.fillWidth: true
    spacing: 12

    property bool radioEnabled: false
    property string activeSsid: ""
    property string activeConnection: ""
    property int signal: 0
    property bool available: true
    property bool scanning: false

    ListModel {
        id: networkModel
    }

    function signalIcon(value) {
        if (value >= 75) return "󰤨";
        if (value >= 50) return "󰤥";
        if (value >= 25) return "󰤢";
        if (value > 0) return "󰤟";
        return "󰤯";
    }

    readonly property string statusIcon: {
        if (!root.available) return "󰖪";
        if (!root.radioEnabled) return "󰤭";
        if (root.activeSsid.length > 0) return root.signalIcon(root.signal);
        return "󰤯";
    }

    readonly property color statusColor: {
        if (!root.available) return Theme.colors.danger;
        if (!root.radioEnabled) return Theme.colors.muted;
        if (root.activeSsid.length > 0) return Theme.colors.success;
        return Theme.colors.accentText;
    }

    readonly property string statusText: {
        if (!root.available) return "NetworkManager unavailable";
        if (!root.radioEnabled) return "Off";
        if (root.activeSsid.length > 0) return "Connected to " + root.activeSsid;
        return "Not connected";
    }

    function refresh() {
        if (!root.available)
            return;
        readRadio.running = true;
        readActive.running = true;
        root.scanning = true;
        readNetworks.running = true;
    }

    function setRadio(enabled) {
        writeRadio.command = ["nmcli", "radio", "wifi", enabled ? "on" : "off"];
        writeRadio.running = true;
    }

    function connectTo(ssid) {
        writeConnect.command = ["nmcli", "device", "wifi", "connect", ssid];
        writeConnect.running = true;
    }

    function disconnect() {
        if (root.activeConnection.length === 0)
            return;
        writeDisconnect.command = ["nmcli", "connection", "down", root.activeConnection];
        writeDisconnect.running = true;
    }

    Process {
        id: readRadio
        command: ["nmcli", "-t", "-f", "WIFI", "general"]

        stdout: StdioCollector {
            onStreamFinished: {
                var lines = text.trim().split("\n");
                root.radioEnabled = lines.length > 0 && lines[0].trim() === "enabled";
                root.available = true;
            }
        }

        onExited: code => {
            if (code !== 0)
                root.available = false;
        }
    }

    Process {
        id: readActive
        command: ["nmcli", "-t", "-f", "NAME,TYPE,DEVICE", "connection", "show", "--active"]

        stdout: StdioCollector {
            onStreamFinished: {
                var lines = text.trim().split("\n");
                var ssid = "";
                for (var i = 0; i < lines.length; i++) {
                    var parts = lines[i].split(":");
                    if (parts.length >= 3 && parts[1] === "802-11-wireless") {
                        ssid = parts[0];
                        break;
                    }
                }
                root.activeSsid = ssid;
                root.activeConnection = ssid;
            }
        }
    }

    Process {
        id: readNetworks
        command: ["nmcli", "-t", "-f", "IN-USE,SIGNAL,SSID,SECURITY", "device", "wifi", "list", "--rescan", "auto"]

        stdout: StdioCollector {
            onStreamFinished: {
                networkModel.clear();
                var lines = text.trim().split("\n");
                for (var i = 0; i < lines.length; i++) {
                    var line = lines[i].trim();
                    if (line.length === 0)
                        continue;
                    var parts = line.split(":");
                    if (parts.length < 3)
                        continue;

                    var inUse = parts[0].trim() === "*";
                    var value = parseInt(parts[1], 10);
                    var strength = isNaN(value) ? 0 : value;
                    var security = parts.length > 3 ? parts[parts.length - 1].trim() : "";
                    var ssid = parts.slice(2, parts.length - 1).join(":").trim();
                    if (ssid.length === 0)
                        continue;

                    networkModel.append({
                        ssid: ssid,
                        signal: strength,
                        security: security,
                        inUse: inUse
                    });
                    if (inUse)
                        root.signal = strength;
                }
            }
        }

        onExited: root.scanning = false
    }

    Process {
        id: writeRadio
        onExited: code => {
            if (code === 0)
                refreshTimer.restart();
        }
    }

    Process {
        id: writeConnect
        onExited: code => {
            if (code === 0)
                refreshTimer.restart();
        }
    }

    Process {
        id: writeDisconnect
        onExited: code => {
            if (code === 0)
                refreshTimer.restart();
        }
    }

    Timer {
        id: refreshTimer
        interval: 400
        repeat: false
        onTriggered: root.refresh()
    }

    Timer {
        interval: 5000
        running: true
        repeat: true
        onTriggered: root.refresh()
    }

    Component.onCompleted: root.refresh()

    PanelHeader {
        icon: root.statusIcon
        iconColor: root.statusColor
        title: "Wi-Fi"
        subtitle: root.statusText

        onCloseRequested: root.closeRequested()

        Switch {
            id: wifiSwitch
            Layout.alignment: Qt.AlignVCenter
            onToggled: root.setRadio(checked)

            indicator: Rectangle {
                implicitWidth: 38
                implicitHeight: 20
                x: parent.leftPadding
                y: parent.height / 2 - height / 2
                color: parent.checked ? Theme.colors.accentSoft : Theme.colors.surfaceAlt
                border.color: parent.checked ? Theme.colors.accent : Theme.colors.border
                border.width: 1

                Rectangle {
                    width: 12
                    height: 12
                    x: parent.parent.checked ? parent.width - width - 4 : 4
                    y: 3
                    color: parent.parent.checked ? Theme.colors.accentText : Theme.colors.muted
                }
            }
        }

        Binding {
            target: wifiSwitch
            property: "checked"
            value: root.radioEnabled
            when: !wifiSwitch.pressed
            restoreMode: Binding.RestoreNone
        }
    }

    Divider {}

    RowLayout {
        Layout.fillWidth: true

        UiLabel {
            Layout.fillWidth: true
            text: "Networks"
            color: Theme.colors.muted
            font.pixelSize: 11
            font.weight: 600
        }

        UiLabel {
            visible: root.scanning
            text: "Scanning…"
            color: Theme.colors.warning
            font.pixelSize: 10
        }

        Button {
            implicitHeight: 26
            text: "Refresh"
            enabled: root.available && root.radioEnabled && !root.scanning
            onClicked: root.refresh()

            font.family: Theme.fontFamily
            font.pixelSize: 11

            background: Rectangle {
                color: parent.hovered ? Theme.colors.surfaceAlt : Theme.colors.surface
                border.color: Theme.colors.border
                border.width: 1
            }

            contentItem: Label {
                text: parent.text
                color: parent.enabled ? Theme.colors.accentText : Theme.colors.muted
                font: parent.font
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
            }
        }
    }

    UiLabel {
        Layout.fillWidth: true
        visible: !root.available
        text: "NetworkManager is unavailable."
        color: Theme.colors.muted
        font.pixelSize: 11
    }

    UiLabel {
        Layout.fillWidth: true
        visible: root.available && !root.radioEnabled
        text: "Wi-Fi is off."
        color: Theme.colors.muted
        font.pixelSize: 11
    }

    UiLabel {
        Layout.fillWidth: true
        visible: root.available && root.radioEnabled && networkModel.count === 0 && !root.scanning
        text: "No networks found."
        color: Theme.colors.muted
        font.pixelSize: 11
    }

    ListView {
        Layout.fillWidth: true
        Layout.preferredHeight: Math.min(contentHeight, 280)
        visible: root.available && root.radioEnabled && networkModel.count > 0
        clip: true
        model: networkModel
        spacing: 0

        delegate: Rectangle {
            required property string ssid
            required property int signal
            required property string security
            required property bool inUse

            width: ListView.view.width
            height: 54
            color: "transparent"

            RowLayout {
                anchors.fill: parent
                spacing: 10

                UiLabel {
                    text: root.signalIcon(signal)
                    color: inUse ? Theme.colors.accentText : Theme.colors.muted
                    font.pixelSize: 18
                }

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 1

                    UiLabel {
                        Layout.fillWidth: true
                        text: ssid
                        font.pixelSize: 12
                        elide: Text.ElideRight
                    }

                    UiLabel {
                        Layout.fillWidth: true
                        text: security && security !== "--" ? security : "Open"
                        color: Theme.colors.muted
                        font.pixelSize: 10
                        elide: Text.ElideRight
                    }
                }

                Button {
                    implicitHeight: 28
                    text: inUse ? "Disconnect" : "Connect"
                    onClicked: inUse ? root.disconnect() : root.connectTo(ssid)

                    font.family: Theme.fontFamily
                    font.pixelSize: 10

                    background: Rectangle {
                        color: parent.hovered ? Theme.colors.accentSoft : Theme.colors.surface
                        border.color: parent.hovered ? Theme.colors.accent : Theme.colors.border
                        border.width: 1
                    }

                    contentItem: Label {
                        text: parent.text
                        color: Theme.colors.accentText
                        font: parent.font
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                    }
                }
            }

            Rectangle {
                anchors.bottom: parent.bottom
                width: parent.width
                height: 1
                color: Theme.colors.border
            }
        }
    }
}
