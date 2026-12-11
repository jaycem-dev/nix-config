import QtQuick
import QtQuick.Controls
import Quickshell
import Quickshell.Wayland

PanelWindow {
    id: popup

    required property QtObject theme
    property int gap: 8

    anchors.top: true
    margins.top: gap
    exclusiveZone: 0
    visible: false
    color: "transparent"
    implicitWidth: message.implicitWidth
    implicitHeight: message.implicitHeight
    mask: Region {}
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "quickshell-osd"

    function present(text: string): void {
        message.text = text;
        popup.visible = true;
        hideTimer.restart();
    }

    Timer {
        id: hideTimer

        interval: 1500
        onTriggered: popup.visible = false
    }

    Label {
        id: message

        anchors.fill: parent
        padding: 10
        color: popup.theme.foreground

        background: Rectangle {
            color: popup.theme.surface
            radius: popup.theme.borderRadius
        }
    }
}
