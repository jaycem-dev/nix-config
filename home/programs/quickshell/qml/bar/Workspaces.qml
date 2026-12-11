pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import Quickshell
import Quickshell.Hyprland

Row {
    id: workspaces

    required property color accent
    readonly property var activeAddresses: Hyprland.monitors.values.map(monitor =>
        monitor.lastIpcObject?.specialWorkspace?.address || monitor.activeWorkspace?.address || "")

    spacing: 8

    function isSpecial(address: string): bool {
        return /^special(?::|$)/.test(address);
    }

    Connections {
        target: Hyprland

        function onRawEvent(event) {
            if (event.name === "activespecialv2")
                Hyprland.refreshMonitors();
        }
    }

    Repeater {
        model: ScriptModel {
            values: [...Hyprland.workspaces.values].sort((a, b) => {
                const groupOrder = Number(workspaces.isSpecial(a.address)) - Number(workspaces.isSpecial(b.address));
                return groupOrder || a.id - b.id;
            })
        }

        delegate: Label {
            id: workspace

            required property HyprlandWorkspace modelData
            readonly property bool active: workspaces.activeAddresses.includes(modelData.address)

            text: modelData.name.replace(/^special:/, "")
            palette.windowText: active ? workspaces.accent : workspaces.palette.windowText

            TapHandler {
                acceptedButtons: Qt.LeftButton
                onTapped: workspace.modelData.activate()
            }
        }
    }
}
