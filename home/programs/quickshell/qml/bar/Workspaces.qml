pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import Quickshell
import Quickshell.Hyprland

Row {
    id: workspaces

    required property color accent
    required property color activeTextColor
    required property real borderRadius
    property int sidePadding: 8
    readonly property var activeAddresses: Hyprland.monitors.values.map(monitor =>
        monitor.lastIpcObject?.specialWorkspace?.address || monitor.activeWorkspace?.address || "")

    spacing: 0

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

            width: label.implicitWidth + 2 * workspaces.sidePadding
            height: label.implicitHeight

            Rectangle {
                anchors.fill: parent
                height: workspace.height
                visible: workspace.active
                color: workspaces.accent
                radius: workspaces.borderRadius
            }

            Label {
                id: label

                anchors.centerIn: parent
                text: workspace.modelData.name.replace(/^special:/, "")
                palette.windowText: workspace.active ? workspaces.activeTextColor : workspaces.palette.windowText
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
