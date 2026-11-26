import QtQuick
import QtQuick.Controls
import "theme.js" as Theme

Slider {
    id: root

    // The stock control has no implicit size once background/handle are
    // replaced. Give it a real hit area so clicks and drags reach the control.
    implicitHeight: 24
    leftPadding: 0
    rightPadding: 0
    topPadding: 10
    bottomPadding: 10

    background: Rectangle {
        x: root.leftPadding
        y: root.topPadding + root.availableHeight / 2 - height / 2
        width: root.availableWidth
        height: 4
        color: Theme.colors.surfaceAlt

        Rectangle {
            width: parent.width * root.visualPosition
            height: parent.height
            color: root.enabled ? Theme.colors.accent : Theme.colors.muted
        }
    }

    handle: Rectangle {
        x: root.leftPadding + root.visualPosition * (root.availableWidth - width)
        y: root.topPadding + root.availableHeight / 2 - height / 2
        width: 12
        height: 18
        color: root.pressed ? Theme.colors.accent : Theme.colors.text
        border.color: root.enabled ? Theme.colors.accent : Theme.colors.muted
        border.width: 1
    }
}
