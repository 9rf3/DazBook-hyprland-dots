import QtQuick
import QtQuick.Layouts
import Quickshell
import "theme.js" as Theme
import "settings.js" as Settings

PanelWindow {
    id: root

    signal hoverEntered()
    signal hoverExited()

    default property alias content: contentArea.data

    visible: false
    focusable: false
    aboveWindows: true
    color: "transparent"

    anchors {
        top: true
        right: true
    }

    margins {
        top: Settings.settings.panel.topMargin
        right: Settings.settings.panel.rightMargin
    }

    implicitWidth: Settings.settings.panel.width
    implicitHeight: contentArea.implicitHeight + 28

    Rectangle {
        anchors.fill: parent
        color: Theme.colors.background
        border.color: Theme.colors.border
        border.width: 1
        radius: Theme.radius
    }

    ColumnLayout {
        id: contentArea
        anchors.fill: parent
        anchors.margins: 14
        spacing: 0
    }

    Item {
        id: hoverTarget
        anchors.fill: parent

        HoverHandler {
            id: hover
            target: hoverTarget

            onHoveredChanged: {
                if (hover.hovered)
                    root.hoverEntered();
                else
                    root.hoverExited();
            }
        }
    }
}
