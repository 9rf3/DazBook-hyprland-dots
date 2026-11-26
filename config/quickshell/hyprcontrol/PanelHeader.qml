import QtQuick
import QtQuick.Layouts
import "theme.js" as Theme

RowLayout {
    id: root

    property string icon: ""
    property string title: ""
    property string subtitle: ""
    property color iconColor: Theme.colors.accentText

    signal closeRequested()

    default property alias actions: actionRow.data

    Layout.fillWidth: true
    spacing: 10

    UiLabel {
        text: root.icon
        color: root.iconColor
        font.pixelSize: 22
        font.weight: 700
    }

    ColumnLayout {
        Layout.fillWidth: true
        spacing: 0

        UiLabel {
            Layout.fillWidth: true
            text: root.title
            font.pixelSize: 15
            font.weight: 700
            elide: Text.ElideRight
        }

        UiLabel {
            Layout.fillWidth: true
            visible: root.subtitle.length > 0
            text: root.subtitle
            color: Theme.colors.muted
            font.pixelSize: 11
            elide: Text.ElideRight
        }
    }

    RowLayout {
        id: actionRow
        spacing: 8
    }

    CloseButton {
        onClicked: root.closeRequested()
    }
}
