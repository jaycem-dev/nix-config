pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io

Scope {
    id: brightness

    readonly property var brightnessCommand: ["brightnessctl", "--class=backlight", "--machine-readable"]
    property int percentage: -1
    property bool refreshPending: false

    signal levelChanged(int percentage)

    function adjust(delta: real): void {
        if (delta !== 0 && !backlight.running) {
            const step = delta > 0 ? "5%+" : "5%-";
            backlight.exec(brightnessCommand.concat(["--min-value=2", "set", step]));
        }
    }

    function refresh(): void {
        refreshPending = backlight.running;
        if (!refreshPending)
            backlight.exec(brightnessCommand.concat(["info"]));
    }

    Component.onCompleted: refresh()

    Process {
        id: backlight

        onExited: {
            if (brightness.refreshPending)
                Qt.callLater(brightness.refresh);
        }

        stdout: StdioCollector {
            onStreamFinished: {
                const match = /^\d+%$/.exec(text.trim().split(",")[3] ?? "");
                const previous = brightness.percentage;
                const next = match ? parseInt(match[0], 10) : -1;
                brightness.percentage = next;
                if (previous >= 0 && next >= 0 && next !== previous)
                    brightness.levelChanged(next);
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
