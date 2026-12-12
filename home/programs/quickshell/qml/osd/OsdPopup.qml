import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland

PanelWindow {
    id: popup

    required property QtObject theme
    property int gap: 15

    anchors.top: true
    margins.top: gap
    exclusiveZone: 0
    visible: false
    color: "transparent"
    implicitWidth: frame.implicitWidth
    implicitHeight: frame.implicitHeight
    mask: Region {}
    BackgroundEffect.blurRegion: Region {
        item: frame.background
        radius: popup.theme.borderRadius
    }
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "quickshell-osd"

    function present(glyph: string, percentage: int): void {
        icon.text = glyph;
        progress.value = Math.max(0, Math.min(100, percentage));
        popup.visible = true;
        hideTimer.restart();
    }

    Timer {
        id: hideTimer

        interval: 1500
        onTriggered: popup.visible = false
    }

    Control {
        id: frame

        anchors.fill: parent
        padding: 12

        background: Rectangle {
            color: popup.theme.surfaceFill
            radius: popup.theme.borderRadius
            border.width: 2
            border.color: popup.theme.accent
        }

        contentItem: RowLayout {
            spacing: 10

            Label {
                id: icon

                color: popup.theme.foreground
                font.family: "Symbols Nerd Font Mono"
                font.pixelSize: 16
            }

            ProgressBar {
                id: progress

                Layout.fillWidth: true
                Layout.preferredWidth: 160
                padding: 0
                to: 100

                background: Rectangle {
                    implicitHeight: 6
                    radius: height / 2
                    color: popup.theme.selection
                }

                contentItem: Item {
                    Rectangle {
                        width: progress.visualPosition * parent.width
                        height: parent.height
                        radius: height / 2
                        color: popup.theme.accent
                    }
                }
            }
        }
    }
}
