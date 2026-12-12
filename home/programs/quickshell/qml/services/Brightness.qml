pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io

Scope {
    id: brightness

    readonly property string icon: "󰃠"
    property int percentage: -1
    property int rawLevel: -1
    property var pendingAdjustments: []

    signal levelChanged(int percentage)

    function adjust(delta: real): void {
        if (delta === 0)
            return;

        pendingAdjustments.push(delta > 0 ? "up" : "down");
        runAdjustment();
    }

    function runAdjustment(): void {
        if (!writer.running && pendingAdjustments.length > 0)
            writer.exec(["brightness-osd", pendingAdjustments.shift()]);
    }

    function readLevel(text: string): void {
        const fields = text.trim().split(",");
        const level = parseInt(fields[2], 10);
        const percentage = parseInt(fields[3], 10);
        if (!(level >= 0 && percentage >= 0))
            return;

        rawLevel = level;
        brightness.percentage = percentage;
    }

    IpcHandler {
        target: "brightness"

        function present(percentage: int, level: int): void {
            brightness.rawLevel = level;
            brightness.percentage = percentage;
            brightness.levelChanged(percentage);
        }
    }

    Process {
        id: writer

        onExited: Qt.callLater(brightness.runAdjustment)
    }

    Process {
        command: ["brightnessctl", "--class=backlight", "--machine-readable", "info"]
        running: true

        stdout: StdioCollector {
            onStreamFinished: {
                if (brightness.rawLevel < 0)
                    brightness.readLevel(text);
            }
        }
    }
}
