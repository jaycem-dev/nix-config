import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland

import "../services"

PanelWindow {
    id: bar

    required property QtObject theme
    required property Brightness brightness

    signal volumeChanged(string icon, int percentage)

    anchors {
        top: true
        left: true
        right: true
    }

    implicitHeight: 26
    color: bar.theme.backgroundFill
    BackgroundEffect.blurRegion: Region {
        item: bar.contentItem
    }
    contentItem.palette.windowText: bar.theme.foreground

    Control {
        id: content

        anchors.fill: bar.contentItem
        font.family: "monospace"
        font.bold: true
        font.pointSize: 10

        Workspaces {
            anchors.left: content.left
            anchors.leftMargin: 4
            anchors.verticalCenter: content.verticalCenter
            accent: bar.theme.accent
            borderRadius: bar.theme.borderRadius
            dimColor: bar.theme.dim
            textColor: bar.theme.background
        }

        DateTime {
            id: dateTime

            anchors.centerIn: content
            accent: bar.theme.accent
        }

        PowerMode {
            id: powerMode

            anchors.right: dateTime.left
            anchors.rightMargin: 2
            anchors.verticalCenter: dateTime.verticalCenter
            leftPadding: 4
            rightPadding: 4
        }

        IdleControl {
            id: idleControl

            barWindow: bar
            mutedColor: bar.theme.muted
            anchors.left: dateTime.right
            anchors.leftMargin: 2
            anchors.verticalCenter: dateTime.verticalCenter
            leftPadding: 4
            rightPadding: 4
        }

        RowLayout {
            anchors.right: content.right
            anchors.rightMargin: 4
            anchors.verticalCenter: content.verticalCenter
            spacing: 4

            TrayStatus {
                id: tray

                fillColor: bar.theme.surfaceFill
                borderRadius: bar.theme.borderRadius
                // Hiding the hover window after the menu opens dismisses its Wayland popup.
                onOpeningMenu: barHover.currentHandler = null
            }

            NetworkStatus {
                id: network
                mutedColor: bar.theme.muted
            }

            BluetoothStatus {
                id: bluetooth
                mutedColor: bar.theme.muted
            }

            NightLight {
                id: nightLight
            }

            DisplayBrightness {
                id: displayBrightness
                brightness: bar.brightness
            }

            VolumeStatus {
                id: volume
                mutedColor: bar.theme.muted
                onLevelChanged: (icon, percentage) => bar.volumeChanged(icon, percentage)
            }

            BatteryStatus {
                id: battery
                warningColor: bar.theme.error
            }
        }
    }

    BarHover {
        id: barHover

        screen: bar.screen
        anchors.top: bar.anchors.top
        anchors.bottom: bar.anchors.bottom
        barContent: content
        // ..tray syntax is to expand all the icons hover targets
        targets: [powerMode, dateTime, idleControl, ...tray.hoverTargets, network, bluetooth, nightLight, displayBrightness, volume, battery]
        background: bar.theme.surfaceFill
        borderRadius: bar.theme.borderRadius
    }
}
