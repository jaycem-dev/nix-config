pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import Quickshell
import Quickshell.Hyprland

Row {
    id: workspaces

    required property color accent
    required property color dimColor
    property int sidePadding: 4
    readonly property var activeAddresses: Hyprland.monitors.values.map(monitor =>
        monitor.lastIpcObject?.specialWorkspace?.address || monitor.activeWorkspace?.address || "")

    spacing: 4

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

    WheelHandler {
        target: null
        acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad

        onWheel: event => {
            const delta = event.angleDelta.y;
            if (delta !== 0)
                Hyprland.dispatch(`hl.dsp.focus({ workspace = "${delta > 0 ? "m-1" : "m+1"}" })`);
        }
    }

    Repeater {
        model: ScriptModel {
            values: [...Hyprland.workspaces.values].sort((a, b) => {
                const groupOrder = Number(workspaces.isSpecial(a.address)) - Number(workspaces.isSpecial(b.address));
                return groupOrder || a.id - b.id;
            })
        }

        delegate: Item {
            id: workspace

            required property HyprlandWorkspace modelData
            readonly property bool active: workspaces.activeAddresses.includes(modelData.address)
            readonly property bool empty: modelData.toplevels.values.length === 0

            width: label.implicitWidth + 2 * workspaces.sidePadding
            height: label.implicitHeight

            Label {
                id: label

                anchors.centerIn: parent
                text: workspace.active ? "󰝥" : workspace.modelData.name.replace(/^special:/, "")
                palette.windowText: {
                    if (workspace.active)
                        return workspaces.accent;
                    return workspace.empty ? workspaces.dimColor : workspaces.palette.windowText;
                }
            }

            HoverHandler {
                cursorShape: Qt.PointingHandCursor
            }

            TapHandler {
                acceptedButtons: Qt.LeftButton
                onTapped: workspace.modelData.activate()
            }
        }
    }
}
