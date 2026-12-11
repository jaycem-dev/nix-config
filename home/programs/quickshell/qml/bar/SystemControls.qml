pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import Quickshell.Bluetooth
import Quickshell.Networking
import Quickshell.Services.Pipewire
import Quickshell.Services.UPower

import ".."

RowLayout {
    id: controls

    required property color batteryWarningColor
    required property color mutedColor
    required property Brightness displayBrightness
    readonly property list<Item> hoverTargets: [network, bluetooth, brightness, volume, battery]

    signal volumeChanged(string message)

    spacing: 12

    function percent(value: real): string {
        return Math.round(value * 100) + "%";
    }

    component Status: RowLayout {
        id: status

        required property string icon
        property color iconColor: palette.windowText
        property string value: ""
        property string desktopEntryId: ""
        property Component hoverContent
        readonly property int hoverCursor: desktopEntryId !== "" ? Qt.PointingHandCursor : Qt.ArrowCursor

        spacing: 4

        Label {
            color: status.iconColor
            font.family: "Symbols Nerd Font Mono"
            text: status.icon
        }

        Label {
            visible: text !== ""
            text: status.value
        }

        TapHandler {
            enabled: status.desktopEntryId !== ""
            acceptedButtons: Qt.LeftButton
            onTapped: DesktopEntries.byId(status.desktopEntryId)?.execute()
        }
    }

    Status {
        id: network

        readonly property NetworkDevice device: {
            const devices = Networking.devices.values;
            return devices.find(device => device.connected && device.type === DeviceType.Wired)
                ?? devices.find(device => device.connected && device.type === DeviceType.Wifi)
                ?? null;
        }
        readonly property bool wired: device?.type === DeviceType.Wired
        readonly property bool wifiEnabled: Networking.wifiEnabled && Networking.wifiHardwareEnabled

        desktopEntryId: "impala"
        palette.windowText: device ? controls.palette.windowText : controls.mutedColor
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

    Status {
        id: bluetooth

        readonly property bool powered: Bluetooth.adapters.values.some(adapter => adapter.enabled)
        readonly property var connectedDevices: Bluetooth.devices.values.filter(device => device.connected)

        desktopEntryId: "bluetui"
        palette.windowText: powered && connectedDevices.length > 0 ? controls.palette.windowText : controls.mutedColor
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

                        text: modelData.name + (modelData.batteryAvailable ? " · " + controls.percent(modelData.battery) : "")
                    }
                }
            }
        }
    }

    DisplayBrightness {
        id: brightness

        brightness: controls.displayBrightness
    }

    Status {
        id: volume

        readonly property PwNode output: Pipewire.defaultAudioSink
        readonly property PwNode input: Pipewire.defaultAudioSource

        function audioDetails(node: PwNode): string {
            const name = node.description || node.nickname || node.name;
            return node.audio ? name + " · " + controls.percent(node.audio.volume) : name;
        }

        function announceVolume(): void {
            const audio = output?.audio;
            if (audio && output.ready)
                controls.volumeChanged(audio.muted ? "Volume muted" : "Volume " + controls.percent(audio.volume));
        }

        desktopEntryId: "org.pulseaudio.pavucontrol"
        palette.windowText: output?.audio?.muted ? controls.mutedColor : controls.palette.windowText
        icon: output?.audio?.muted ? "󰝟" : "󰕾"
        value: output?.audio ? controls.percent(output.audio.volume) : ""

        PwObjectTracker {
            objects: [volume.output, volume.input]
        }

        Connections {
            target: volume.output?.ready ? volume.output.audio : null

            function onVolumesChanged(): void {
                volume.announceVolume();
            }

            function onMutedChanged(): void {
                volume.announceVolume();
            }
        }

        WheelHandler {
            target: null
            acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad

            onWheel: event => {
                const audio = volume.output?.audio;
                const delta = event.angleDelta.y;
                if (audio && delta !== 0)
                    audio.volume = Math.max(0, Math.min(1, audio.volume + delta / 120 * 0.05));
            }
        }

        hoverContent: Component {
            Column {
                spacing: 4

                Label {
                    text: volume.output ? "Output · " + volume.audioDetails(volume.output) : "No audio output"
                }

                Label {
                    text: volume.input ? "Input · " + volume.audioDetails(volume.input) : "No audio input"
                }
            }
        }
    }

    Status {
        id: battery

        readonly property UPowerDevice power: UPower.displayDevice
        readonly property bool charging: power.state === UPowerDeviceState.Charging
        readonly property real secondsRemaining: charging ? power.timeToFull : power.timeToEmpty
        readonly property int level: Math.max(0, Math.min(4, Math.floor(power.percentage * 5)))

        visible: power.ready && power.isLaptopBattery && power.isPresent
        iconColor: power.percentage < 0.4 ? controls.batteryWarningColor : palette.windowText
        icon: charging ? "󰂄" : ["󰁻", "󰁽", "󰁿", "󰂁", "󰁹"][level]
        value: controls.percent(power.percentage)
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
}
