import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell

import "../services"

RowLayout {
    id: status

    required property string icon
    property color iconColor: palette.windowText
    property color valueColor: palette.windowText
    property string value: ""
    property string desktopEntryId: ""
    property Component hoverContent
    readonly property int hoverCursor: desktopEntryId !== "" ? Qt.PointingHandCursor : Qt.ArrowCursor

    spacing: 0

    function percent(value: real): string {
        return Math.round(value * 100) + "%";
    }

    function launch(): void {
        const entry = DesktopEntries.byId(status.desktopEntryId)
            ?? DesktopEntries.heuristicLookup(status.desktopEntryId);
        if (!entry)
            return;

        ShellExec.launch(entry);
    }

    Label {
        color: status.iconColor
        font.family: "Symbols Nerd Font Mono"
        leftPadding: 4
        rightPadding: 4
        text: status.icon
    }

    Label {
        color: status.valueColor
        rightPadding: 4
        visible: text !== ""
        text: status.value
    }

    TapHandler {
        enabled: status.desktopEntryId !== ""
        acceptedButtons: Qt.LeftButton
        onPressedChanged: {
            if (pressed)
                status.launch();
        }
    }
}
