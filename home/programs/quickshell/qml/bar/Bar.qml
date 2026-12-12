import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell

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
    color: bar.theme.background
    contentItem.palette.windowText: bar.theme.foreground

    Control {
        id: content

        anchors.fill: bar.contentItem
        font.family: "monospace"
        font.bold: true
        font.pointSize: 10

        Workspaces {
            anchors.left: content.left
            anchors.leftMargin: 8
            anchors.verticalCenter: content.verticalCenter
            accent: bar.theme.accent
        }

        DateTime {
            id: dateTime

            anchors.centerIn: content
            accent: bar.theme.accent
        }

        PowerMode {
            id: powerMode

            anchors.right: dateTime.left
            anchors.rightMargin: 8
            anchors.verticalCenter: dateTime.verticalCenter
        }

        IdleControl {
            id: idleControl

            barWindow: bar
            mutedColor: bar.theme.muted
            anchors.left: dateTime.right
            anchors.leftMargin: 8
            anchors.verticalCenter: dateTime.verticalCenter
        }

        RowLayout {
            anchors.right: content.right
            anchors.rightMargin: 8
            anchors.verticalCenter: content.verticalCenter
            spacing: 12

            NetworkStatus {
                id: network
                mutedColor: bar.theme.muted
            }

            BluetoothStatus {
                id: bluetooth
                mutedColor: bar.theme.muted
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
        screen: bar.screen
        barContent: content
        targets: [powerMode, dateTime, idleControl, network, bluetooth, displayBrightness, volume, battery]
        background: bar.theme.surface
        borderRadius: bar.theme.borderRadius
    }
}
