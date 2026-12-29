pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import Quickshell.Wayland

Label {
    id: control

    required property QtObject barWindow
    required property color mutedColor
    readonly property int hoverCursor: Qt.PointingHandCursor
    property Component hoverContent: Component {
        Label {
            text: inhibitor.enabled ? "Idle inhibition on" : "Idle inhibition off"
        }
    }

    font.family: "Symbols Nerd Font Mono"
    color: inhibitor.enabled ? palette.windowText : mutedColor
    text: inhibitor.enabled ? "󰅶" : "󰾪"

    IdleInhibitor {
        id: inhibitor
        window: control.barWindow
    }

    TapHandler {
        acceptedButtons: Qt.LeftButton
        onTapped: inhibitor.enabled = !inhibitor.enabled
    }
}
