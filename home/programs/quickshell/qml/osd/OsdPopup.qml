pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import Quickshell
import Quickshell.Wayland

PanelWindow {
    id: popup

    required property QtObject theme
    property int gap: 20
    property string icon
    property int level

    anchors.top: true
    margins.top: gap
    exclusiveZone: 0
    visible: false
    color: "transparent"
    implicitWidth: 210
    implicitHeight: 30
    mask: Region {}
    BackgroundEffect.blurRegion: Region {
        item: frame
        radius: popup.theme.borderRadius
    }
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
    WlrLayershell.namespace: "quickshell-osd"

    function present(glyph: string, percentage: int): void {
        popup.icon = glyph;
        popup.level = Math.max(0, Math.min(100, percentage));
        popup.visible = true;
        hideTimer.restart();
    }

    Timer {
        id: hideTimer

        interval: 1500
        onTriggered: popup.visible = false
    }

    component LevelFace: Rectangle {
        id: face

        required property color textColor

        width: popup.width
        height: popup.height
        radius: popup.theme.borderRadius
        border.width: 2
        border.color: popup.theme.accent

        Row {
            anchors.left: parent.left
            anchors.verticalCenter: parent.verticalCenter
            leftPadding: 10
            spacing: 8

            Label {
                anchors.verticalCenter: parent.verticalCenter
                text: popup.icon
                color: face.textColor
                font.family: "Symbols Nerd Font Mono"
		font.bold: true
            }

            Label {
                anchors.verticalCenter: parent.verticalCenter
                text: popup.level + "%"
                color: face.textColor
		font.bold: true
            }
        }
    }

    LevelFace {
        id: frame

        color: popup.theme.surfaceFill
        textColor: popup.theme.foreground
    }

    Item {
        width: frame.width * popup.level / 100
        height: frame.height
        clip: true

        LevelFace {
            color: popup.theme.accent
            textColor: popup.theme.background
        }
    }
}
