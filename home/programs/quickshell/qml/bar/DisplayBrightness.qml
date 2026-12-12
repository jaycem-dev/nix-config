pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls

import "../services"

StatusItem {
    id: display

    required property Brightness brightness
    hoverContent: Component {
        Label {
            text: "Display brightness"
        }
    }

    visible: brightness.percentage >= 0
    icon: brightness.icon
    value: brightness.percentage + "%"

    WheelHandler {
        target: null
        acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
        onWheel: event => display.brightness.adjust(event.angleDelta.y)
    }
}
