import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import Quickshell.Bluetooth
import "theme.js" as Theme

ColumnLayout {
    id: root

    signal closeRequested()

    Layout.fillWidth: true
    spacing: 12

    property var adapter: Bluetooth.defaultAdapter

    readonly property bool hasAdapter: adapter !== null
    readonly property bool powered: hasAdapter && adapter.enabled
    readonly property int deviceCount: adapter ? adapter.devices.values.length : 0

    readonly property var connectedDevice: {
        if (!adapter)
            return null;
        var devices = adapter.devices.values;
        for (var i = 0; i < devices.length; i++) {
            if (devices[i].connected)
                return devices[i];
        }
        return null;
    }

    readonly property bool pairing: {
        if (!adapter || !adapter.enabled)
            return false;
        if (adapter.discovering)
            return true;
        var devices = adapter.devices.values;
        for (var i = 0; i < devices.length; i++) {
            if (devices[i].pairing)
                return true;
        }
        return false;
    }

    readonly property string statusIcon: {
        if (!hasAdapter || !powered)
            return "󰂲";
        if (connectedDevice)
            return "󰂱";
        if (pairing)
            return "󰂴";
        return "󰂯";
    }

    readonly property color statusColor: {
        if (!hasAdapter)
            return Theme.colors.danger;
        if (!powered)
            return Theme.colors.muted;
        if (connectedDevice)
            return Theme.colors.success;
        if (pairing)
            return Theme.colors.warning;
        return Theme.colors.accentText;
    }

    readonly property string statusText: {
        if (!hasAdapter)
            return "No adapter found";
        if (!powered)
            return "Off";
        if (connectedDevice)
            return "Connected to " + deviceName(connectedDevice);
        if (pairing)
            return "Pairing…";
        return "On";
    }

    function deviceName(device) {
        if (!device)
            return "Unknown device";
        return device.name || device.deviceName || "Unknown device";
    }

    function deviceIcon(icon) {
        if (!icon)
            return "󰂯";
        if (icon.indexOf("headset") >= 0)
            return "󰋎";
        if (icon.indexOf("headphone") >= 0)
            return "󰋋";
        if (icon.indexOf("phone") >= 0)
            return "󰏲";
        if (icon.indexOf("computer") >= 0 || icon.indexOf("laptop") >= 0)
            return "󰌢";
        if (icon.indexOf("keyboard") >= 0)
            return "󰌌";
        if (icon.indexOf("mouse") >= 0)
            return "󰍽";
        if (icon.indexOf("audio") >= 0)
            return "󰓃";
        return "󰂯";
    }

    function deviceStatus(device) {
        if (device.connected)
            return "Connected";
        if (device.pairing)
            return "Pairing…";
        if (device.paired)
            return "Paired";
        return "Available";
    }

    function deviceStatusColor(device) {
        if (device.connected)
            return Theme.colors.success;
        if (device.pairing)
            return Theme.colors.warning;
        return Theme.colors.muted;
    }

    PanelHeader {
        icon: root.statusIcon
        iconColor: root.statusColor
        title: "Bluetooth"
        subtitle: root.statusText

        onCloseRequested: root.closeRequested()

        Switch {
            id: btSwitch
            Layout.alignment: Qt.AlignVCenter
            enabled: root.hasAdapter
            onToggled: if (root.adapter) root.adapter.enabled = checked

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
            target: btSwitch
            property: "checked"
            value: root.adapter ? root.adapter.enabled : false
            when: !btSwitch.pressed
            restoreMode: Binding.RestoreNone
        }
    }

    Divider {}

    RowLayout {
        Layout.fillWidth: true

        UiLabel {
            Layout.fillWidth: true
            text: "Devices"
            color: Theme.colors.muted
            font.pixelSize: 11
            font.weight: 600
        }

        Button {
            implicitHeight: 26
            text: root.adapter && root.adapter.discovering ? "Stop" : "Scan"
            enabled: root.hasAdapter && root.powered
            onClicked: if (root.adapter) root.adapter.discovering = !root.adapter.discovering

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
        visible: !root.hasAdapter
        text: "Bluetooth is unavailable."
        color: Theme.colors.muted
        font.pixelSize: 11
    }

    UiLabel {
        Layout.fillWidth: true
        visible: root.hasAdapter && !root.powered
        text: "Bluetooth is off."
        color: Theme.colors.muted
        font.pixelSize: 11
    }

    ListView {
        Layout.fillWidth: true
        Layout.preferredHeight: Math.min(contentHeight, 300)
        visible: root.hasAdapter && root.powered
        clip: true
        spacing: 0
        model: root.adapter ? root.adapter.devices : null

        delegate: Rectangle {
            required property var modelData

            width: ListView.view.width
            height: 54
            color: "transparent"

            RowLayout {
                anchors.fill: parent
                spacing: 10

                UiLabel {
                    text: root.deviceIcon(modelData.icon)
                    color: modelData.connected ? Theme.colors.text : Theme.colors.muted
                    font.pixelSize: 18
                }

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 1

                    UiLabel {
                        Layout.fillWidth: true
                        text: root.deviceName(modelData)
                        font.pixelSize: 12
                        elide: Text.ElideRight
                    }

                    RowLayout {
                        spacing: 6

                        UiLabel {
                            text: root.deviceStatus(modelData)
                            color: root.deviceStatusColor(modelData)
                            font.pixelSize: 10
                        }

                        UiLabel {
                            visible: modelData.battery > 0
                            text: "· " + modelData.battery + "%"
                            color: Theme.colors.muted
                            font.pixelSize: 10
                        }
                    }
                }

                Button {
                    implicitHeight: 28
                    text: modelData.pairing ? "Pairing…"
                        : modelData.connected ? "Disconnect"
                        : modelData.paired ? "Connect"
                        : "Pair"
                    enabled: !modelData.pairing

                    font.family: Theme.fontFamily
                    font.pixelSize: 10

                    onClicked: {
                        if (modelData.connected)
                            modelData.disconnect();
                        else if (modelData.paired)
                            modelData.connect();
                        else
                            modelData.pair();
                    }

                    background: Rectangle {
                        color: parent.hovered ? Theme.colors.accentSoft : Theme.colors.surface
                        border.color: parent.hovered ? Theme.colors.accent : Theme.colors.border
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

            Rectangle {
                anchors.bottom: parent.bottom
                width: parent.width
                height: 1
                color: Theme.colors.border
            }
        }
    }

    UiLabel {
        Layout.fillWidth: true
        visible: root.hasAdapter && root.powered && root.deviceCount === 0
        text: root.adapter && root.adapter.discovering ? "Searching for devices…" : "No devices found."
        color: Theme.colors.muted
        font.pixelSize: 11
    }
}
