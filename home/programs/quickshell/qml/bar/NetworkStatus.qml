pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import Quickshell.Networking

StatusItem {
    id: network

    required property color mutedColor

    readonly property NetworkDevice device: {
        const devices = Networking.devices.values;
        return devices.find(device => device.connected && device.type === DeviceType.Wired)
            ?? devices.find(device => device.connected && device.type === DeviceType.Wifi)
            ?? null;
    }
    readonly property bool wired: device?.type === DeviceType.Wired
    readonly property bool wifiEnabled: Networking.wifiEnabled && Networking.wifiHardwareEnabled

    desktopEntryId: "impala"
    iconColor: device ? palette.windowText : mutedColor
    icon: {
        if (device)
            return wired ? "󰈀" : "󰤥";
        return wifiEnabled ? "󰤫" : "󰤮";
    }

    hoverContent: Component {
        Label {
            text: {
                if (network.device)
                    return (network.wired ? "Ethernet" : "Wi-Fi") + " · " + network.device.name;
                return network.wifiEnabled ? "Disconnected" : "Wi-Fi off";
            }
        }
    }
}
