pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io

Scope {
    id: brightness

    readonly property string icon: "󰃠"
    property int percentage: -1
    property int rawLevel: -1
    property bool refreshPending: false
    property bool showRequested: false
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
            writer.exec(["brightnessctl", "--class=backlight", "--quiet",
                "--min-value=2", "set", pendingAdjustments.shift()]);
    }

    function refresh(): void {
        refreshPending = reader.running;
        if (!refreshPending)
            reader.running = true;
    }

    Component.onCompleted: refresh()

    IpcHandler {
        target: "brightness"

        function show(): void {
            brightness.showRequested = true;
            brightness.refresh();
        }
    }

    Process {
        id: writer

        onExited: Qt.callLater(brightness.runAdjustment)
    }

    Process {
        id: reader

        command: ["brightnessctl", "--class=backlight", "--machine-readable", "info"]
        onExited: {
            if (brightness.refreshPending)
                Qt.callLater(brightness.refresh);
        }

        stdout: StdioCollector {
            onStreamFinished: {
                const fields = text.trim().split(",");
                const level = parseInt(fields[2], 10);
                const percentage = parseInt(fields[3], 10);
                const previous = brightness.rawLevel;
                if (!(level >= 0 && percentage >= 0)) {
                    brightness.rawLevel = -1;
                    brightness.percentage = -1;
                    return;
                }

                brightness.rawLevel = level;
                brightness.percentage = percentage;
                const requested = brightness.showRequested && !brightness.refreshPending;
                if (requested)
                    brightness.showRequested = false;
                if (requested || (previous >= 0 && level !== previous))
                    brightness.levelChanged(brightness.percentage);
            }
        }
    }

    Process {
        // The kernel reports backlight changes through uevents.
        command: ["udevadm", "monitor", "--kernel", "--subsystem-match=backlight"]
        running: true

        stdout: SplitParser {
            onRead: line => {
                if (line.startsWith("KERNEL"))
                    brightness.refresh();
            }
        }
    }
}
