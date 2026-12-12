pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import Quickshell
import Quickshell.Io
import Quickshell.Services.Pipewire

StatusItem {
    id: volume

    required property color mutedColor

    readonly property PwNode output: Pipewire.defaultAudioSink
    readonly property PwNode input: Pipewire.defaultAudioSource
    property int percentage: -1
    property bool muted: false

    signal levelChanged(string icon, int percentage)

    onOutputChanged: percentage = -1

    function audioDetails(node: PwNode): string {
        const name = node.description || node.nickname || node.name;
        return node.audio ? name + " · " + volume.percent(node.audio.volume) : name;
    }

    function outputIcon(muted: bool): string {
        return muted ? "󰝟" : "󰕾";
    }

    desktopEntryId: "org.pulseaudio.pavucontrol"
    iconColor: (percentage >= 0 ? muted : output?.audio?.muted) ? mutedColor : palette.windowText
    valueColor: iconColor
    icon: outputIcon(percentage >= 0 ? muted : (output?.audio?.muted ?? false))
    value: percentage >= 0 ? percentage + "%" : (output?.audio ? volume.percent(output.audio.volume) : "")

    PwObjectTracker {
        objects: [volume.output, volume.input]
    }

    IpcHandler {
        target: "volume"

        function present(percentage: int, muted: bool): void {
            volume.percentage = percentage;
            volume.muted = muted;
            volume.levelChanged(volume.outputIcon(muted), percentage);
        }
    }

    WheelHandler {
        target: null
        acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad

        onWheel: event => {
            const delta = event.angleDelta.y;
            if (delta !== 0)
                Quickshell.execDetached(["volume-osd", delta > 0 ? "up" : "down"]);
        }
    }

    hoverContent: Component {
        Column {
            spacing: 4

            Label {
                text: volume.output ? "Output · " + (volume.output.description || volume.output.nickname || volume.output.name)
                    + (volume.value ? " · " + volume.value : "") : "No audio output"
            }

            Label {
                text: volume.input ? "Input · " + volume.audioDetails(volume.input) : "No audio input"
            }
        }
    }
}
