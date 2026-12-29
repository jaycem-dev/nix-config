pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import Quickshell.Services.UPower

StatusItem {
    id: battery

    required property color warningColor

    readonly property UPowerDevice power: UPower.displayDevice
    readonly property bool charging: power.state === UPowerDeviceState.Charging
    readonly property real secondsRemaining: charging ? power.timeToFull : power.timeToEmpty
    readonly property int level: Math.max(0, Math.min(4, Math.floor(power.percentage * 5)))

    visible: power.ready && power.isLaptopBattery && power.isPresent
    iconColor: power.percentage <= 0.3 ? warningColor : palette.windowText
    icon: charging ? "󰂄" : ["󰁻", "󰁽", "󰁿", "󰂁", "󰁹"][level]
    value: battery.percent(power.percentage)
    hoverContent: secondsRemaining > 0 ? batteryDetails : null

    Component {
        id: batteryDetails

        Label {
            readonly property int minutes: Math.ceil(battery.secondsRemaining / 60)
            readonly property int hours: Math.floor(minutes / 60)
            readonly property string duration: (hours > 0 ? hours + "h " : "") + minutes % 60 + "m"

            text: duration + (battery.charging ? " until full" : " remaining")
        }
    }
}
