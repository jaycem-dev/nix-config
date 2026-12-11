pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

import ".."

RowLayout {
    id: display

    required property Brightness brightness
    readonly property Component hoverContent: Component {
        Label {
            text: "Display brightness"
        }
    }

    spacing: 4
    visible: brightness.percentage >= 0

    Label {
        font.family: "Symbols Nerd Font Mono"
        text: "󰃠"
    }

    Label {
        text: display.brightness.percentage + "%"
    }

    WheelHandler {
        target: null
        acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
        onWheel: event => display.brightness.adjust(event.angleDelta.y)
    }
}
