import QtQuick
import QtQuick.Controls
import Quickshell
import Quickshell.Io

Label {
    readonly property int hoverCursor: Qt.PointingHandCursor
    property Component hoverContent: Component {
        Label {
            text: "Toggle night light (3000 K)"
        }
    }

    font.family: "Symbols Nerd Font Mono"
    leftPadding: 4
    rightPadding: 4
    text: "󰖔"

    TapHandler {
        acceptedButtons: Qt.LeftButton
        onTapped: hyprsunset.running = true
    }

    Process {
        id: hyprsunset
        command: ["hyprctl", "hyprsunset", "identity", "get"]

        stdout: StdioCollector {
            onStreamFinished: {
                const identity = text.trim();
                if (identity === "true")
                    Quickshell.execDetached(["hyprctl", "hyprsunset", "temperature", "3000"]);
                else if (identity === "false")
                    Quickshell.execDetached(["hyprctl", "hyprsunset", "identity"]);
            }
        }
    }
}
