import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import Quickshell.Services.Pipewire
import "theme.js" as Theme

ColumnLayout {
    id: root

    signal closeRequested()

    Layout.fillWidth: true
    spacing: 12

    PwObjectTracker {
        objects: Pipewire.nodes.values
    }

    property var sink: Pipewire.defaultAudioSink
    property var sinks: Pipewire.nodes.values.filter(function(node) {
        return node.isSink && !node.isStream && node.audio !== null;
    })
    property var streams: Pipewire.nodes.values.filter(function(node) {
        return node.isStream && node.audio !== null && node.ready;
    })

    function nodeTitle(node) {
        if (!node)
            return "No output device";
        return node.nickname || node.description || node.name || "Audio device";
    }

    function volumePercent(audio) {
        return audio ? Math.round(audio.volume * 100) : 0;
    }

    function volumeIcon(audio) {
        if (!audio || audio.muted)
            return "󰝟";
        if (audio.volume <= 0.01)
            return "󰖁";
        if (audio.volume < 0.4)
            return "󰕿";
        if (audio.volume < 0.7)
            return "󰖀";
        return "󰕾";
    }

    PanelHeader {
        icon: root.volumeIcon(root.sink ? root.sink.audio : null)
        iconColor: root.sink && root.sink.audio && root.sink.audio.muted
                   ? Theme.colors.muted : Theme.colors.accentText
        title: "Audio"
        subtitle: root.nodeTitle(root.sink)

        onCloseRequested: root.closeRequested()
    }

    Divider {}

    ColumnLayout {
        Layout.fillWidth: true
        spacing: 4

        RowLayout {
            Layout.fillWidth: true

            UiLabel {
                Layout.fillWidth: true
                text: "Output volume"
                color: Theme.colors.muted
                font.pixelSize: 11
                font.weight: 600
            }

            UiLabel {
                text: root.sink && root.sink.audio
                      ? root.volumePercent(root.sink.audio) + "%"
                      : "—"
                font.pixelSize: 12
                font.weight: 700
            }
        }

        RowLayout {
            Layout.fillWidth: true
            spacing: 10

            Button {
                implicitWidth: 34
                implicitHeight: 34
                enabled: !!root.sink && !!root.sink.audio
                onClicked: root.sink.audio.muted = !root.sink.audio.muted

                background: Rectangle {
                    color: parent.hovered ? Theme.colors.surfaceAlt : Theme.colors.surface
                    border.color: parent.hovered ? Theme.colors.accent : Theme.colors.border
                    border.width: 1
                }

                contentItem: Label {
                    text: root.volumeIcon(root.sink ? root.sink.audio : null)
                    color: root.sink && root.sink.audio && root.sink.audio.muted
                           ? Theme.colors.muted : Theme.colors.accentText
                    font.family: Theme.fontFamily
                    font.pixelSize: 18
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                }
            }

            StyledSlider {
                id: volumeSlider
                Layout.fillWidth: true
                from: 0
                to: 1.5
                stepSize: 0.01
                enabled: !!root.sink && !!root.sink.audio

                onMoved: {
                    if (root.sink && root.sink.audio) {
                        root.sink.audio.volume = value;
                        root.sink.audio.muted = false;
                    }
                }
            }

            Binding {
                target: volumeSlider
                property: "value"
                value: root.sink && root.sink.audio ? root.sink.audio.volume : 0
                when: !volumeSlider.pressed
                restoreMode: Binding.RestoreNone
            }
        }
    }

    Divider {}

    ColumnLayout {
        Layout.fillWidth: true
        spacing: 6

        UiLabel {
            Layout.fillWidth: true
            text: "Output device"
            color: Theme.colors.muted
            font.pixelSize: 11
            font.weight: 600
        }

        Repeater {
            model: root.sinks

            delegate: Button {
                id: sinkButton
                required property var modelData

                Layout.fillWidth: true
                implicitHeight: 34
                onClicked: Pipewire.preferredDefaultAudioSink = modelData

                background: Rectangle {
                    color: root.sink === modelData
                           ? Theme.colors.accentSoft
                           : (sinkButton.hovered ? Theme.colors.surfaceAlt : Theme.colors.surface)
                    border.color: root.sink === modelData
                                  ? Theme.colors.accent : Theme.colors.border
                    border.width: 1
                }

                contentItem: RowLayout {
                    spacing: 8

                    Label {
                        text: "󰓃"
                        color: root.sink === modelData
                               ? Theme.colors.accentText : Theme.colors.muted
                        font.family: Theme.fontFamily
                        font.pixelSize: 14
                    }

                    Label {
                        Layout.fillWidth: true
                        text: root.nodeTitle(modelData)
                        color: root.sink === modelData
                               ? Theme.colors.accentText : Theme.colors.text
                        font.family: Theme.fontFamily
                        font.pixelSize: 11
                        elide: Text.ElideRight
                        verticalAlignment: Text.AlignVCenter
                    }

                    Label {
                        visible: root.sink === modelData
                        text: "󰄬"
                        color: Theme.colors.accentText
                        font.family: Theme.fontFamily
                        font.pixelSize: 13
                    }
                }
            }
        }

        UiLabel {
            visible: root.sinks.length === 0
            Layout.fillWidth: true
            text: "No output devices."
            color: Theme.colors.muted
            font.pixelSize: 11
        }
    }

    Divider {}

    ColumnLayout {
        Layout.fillWidth: true
        spacing: 6

        RowLayout {
            Layout.fillWidth: true

            UiLabel {
                Layout.fillWidth: true
                text: "Applications"
                color: Theme.colors.muted
                font.pixelSize: 11
                font.weight: 600
            }

            UiLabel {
                visible: root.streams.length > 0
                text: root.streams.length + " active"
                color: Theme.colors.muted
                font.pixelSize: 10
            }
        }

        Repeater {
            model: root.streams

            delegate: ColumnLayout {
                required property var modelData

                Layout.fillWidth: true
                spacing: 0

                RowLayout {
                    Layout.fillWidth: true

                    UiLabel {
                        Layout.fillWidth: true
                        text: root.nodeTitle(modelData)
                        font.pixelSize: 11
                        elide: Text.ElideRight
                    }

                    UiLabel {
                        text: modelData.audio
                              ? Math.round(modelData.audio.volume * 100) + "%"
                              : "—"
                        color: Theme.colors.muted
                        font.pixelSize: 10
                    }
                }

                StyledSlider {
                    id: streamSlider
                    Layout.fillWidth: true
                    from: 0
                    to: 1.5
                    stepSize: 0.01
                    enabled: !!modelData.audio

                    onMoved: {
                        if (modelData.audio) {
                            modelData.audio.volume = value;
                            modelData.audio.muted = false;
                        }
                    }
                }

                Binding {
                    target: streamSlider
                    property: "value"
                    value: modelData.audio ? modelData.audio.volume : 0
                    when: !streamSlider.pressed
                    restoreMode: Binding.RestoreNone
                }
            }
        }

        UiLabel {
            visible: root.streams.length === 0
            Layout.fillWidth: true
            text: "No active streams."
            color: Theme.colors.muted
            font.pixelSize: 11
        }
    }
}
