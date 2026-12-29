pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import Quickshell.Bluetooth

StatusItem {
    id: bluetooth

    required property color mutedColor

    readonly property bool powered: Bluetooth.adapters.values.some(adapter => adapter.enabled)
    readonly property var connectedDevices: Bluetooth.devices.values.filter(device => device.connected)

    desktopEntryId: "bluetui"
    iconColor: powered && connectedDevices.length > 0 ? palette.windowText : mutedColor
    icon: {
        if (!powered)
            return "󰂲";
        return connectedDevices.length > 0 ? "󰂱" : "󰂯";
    }

    hoverContent: Component {
        Column {
            spacing: 4

            Label {
                visible: !bluetooth.powered || bluetooth.connectedDevices.length === 0
                text: bluetooth.powered ? "No connected devices" : "Bluetooth off"
            }

            Repeater {
                model: bluetooth.powered ? bluetooth.connectedDevices : []

                delegate: Label {
                    required property BluetoothDevice modelData

                    text: modelData.name + (modelData.batteryAvailable ? " · " + bluetooth.percent(modelData.battery) : "")
                }
            }
        }
    }
}
