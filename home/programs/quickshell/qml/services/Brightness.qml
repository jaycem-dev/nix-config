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

        pendingAdjustments.push(delta > 0 ? "5%+" : "5%-");
        runAdjustment();
    }

    function runAdjustment(): void {
        if (!writer.running && pendingAdjustments.length > 0)
            writer.exec(["brightnessctl", "--class=backlight", "--machine-readable",
                "--min-value=2", "set", pendingAdjustments.shift()]);
    }

    function readLevel(text: string, announce: bool): void {
        const fields = text.trim().split(",");
        const level = parseInt(fields[2], 10);
        const percentage = parseInt(fields[3], 10);
        if (!(level >= 0 && percentage >= 0))
            return;

        const changed = rawLevel >= 0 && level !== rawLevel;
        rawLevel = level;
        brightness.percentage = percentage;
        if (announce && changed)
            levelChanged(percentage);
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

        stdout: StdioCollector {
            onStreamFinished: brightness.readLevel(text, true)
        }

        onExited: Qt.callLater(brightness.runAdjustment)
    }

    Process {
        command: ["brightnessctl", "--class=backlight", "--machine-readable", "info"]
        running: true

        stdout: StdioCollector {
            onStreamFinished: {
                if (brightness.rawLevel < 0)
                    brightness.readLevel(text, false);
            }
        }
    }
}
