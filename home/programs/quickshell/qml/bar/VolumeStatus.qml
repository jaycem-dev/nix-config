pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import Quickshell.Io
import Quickshell.Services.Pipewire

StatusItem {
    id: volume

    required property color mutedColor

    readonly property PwNode output: Pipewire.defaultAudioSink
    readonly property PwNode input: Pipewire.defaultAudioSource
    property int percentage: -1
    property bool muted: false
    property bool refreshPending: false
    property bool showRequested: false

    signal levelChanged(string icon, int percentage)

    onOutputChanged: Qt.callLater(refreshVolume)
    Component.onCompleted: refreshVolume()

    function audioDetails(node: PwNode): string {
        const name = node.description || node.nickname || node.name;
        return node.audio ? name + " · " + volume.percent(node.audio.volume) : name;
    }

    function outputIcon(muted: bool): string {
        return muted ? "󰝟" : "󰕾";
    }

    function refreshVolume(): void {
        refreshPending = volumeReader.running;
        if (!refreshPending)
            volumeReader.running = true;
    }

    function adjustVolume(delta: real): void {
        const audio = output?.audio;
        if (audio && output.ready && delta !== 0)
            audio.volume = Math.max(0, Math.min(1, audio.volume + delta));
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

        function show(): void {
            volume.showRequested = true;
            volume.refreshVolume();
        }
    }

    Process {
        id: volumeReader

        command: ["sh", "-c", "if command -v pactl >/dev/null; then exec pactl --format=json list sinks; else exec wpctl get-volume @DEFAULT_AUDIO_SINK@; fi"]
        environment: ({ LC_ALL: "C" })
        onExited: {
            if (volume.refreshPending)
                Qt.callLater(volume.refreshVolume);
        }

        stdout: StdioCollector {
            onStreamFinished: {
                const result = text.trim();
                if (!result) {
                    volume.percentage = -1;
                    return;
                }

                let percentage;
                let muted;
                if (result.startsWith("[")) {
                    const sink = JSON.parse(result).find(sink => sink.name === volume.output?.name);
                    const channel = Object.values(sink?.volume ?? {})[0];
                    percentage = parseInt(channel?.value_percent, 10);
                    muted = sink?.mute ?? false;
                } else {
                    // wpctl prints a fixed two-decimal fraction, such as 0.41 for 41%.
                    const match = /^Volume: (\d+)\.(\d{2})( \[MUTED\])?$/.exec(result);
                    percentage = match ? Number(match[1] + match[2]) : NaN;
                    muted = !!match?.[3];
                }
                if (Number.isNaN(percentage)) {
                    volume.percentage = -1;
                    return;
                }

                const changed = volume.percentage >= 0
                    && (volume.percentage !== percentage || volume.muted !== muted);
                const requested = volume.showRequested && !volume.refreshPending;
                volume.percentage = percentage;
                volume.muted = muted;
                if (requested)
                    volume.showRequested = false;
                if (requested || changed)
                    volume.levelChanged(volume.outputIcon(muted), percentage);
            }
        }
    }

    Connections {
        target: volume.output?.ready ? volume.output.audio : null

        function onVolumesChanged(): void {
            volume.refreshVolume();
        }

        function onMutedChanged(): void {
            volume.refreshVolume();
        }
    }

    WheelHandler {
        target: null
        acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad

        onWheel: event => volume.adjustVolume(event.angleDelta.y / 120 * 0.05)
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
