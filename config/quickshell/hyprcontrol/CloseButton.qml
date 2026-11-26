import QtQuick
import QtQuick.Controls
import "theme.js" as Theme

Button {
    id: root

    implicitWidth: 26
    implicitHeight: 26
    text: "󰅖"
    hoverEnabled: true

    font.family: Theme.fontFamily
    font.pixelSize: 14

    background: Rectangle {
        color: root.hovered ? Theme.colors.surfaceAlt : "transparent"
        radius: Theme.radius
    }

    contentItem: Label {
        text: root.text
        color: root.hovered ? Theme.colors.text : Theme.colors.muted
        font: root.font
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
    }
}
