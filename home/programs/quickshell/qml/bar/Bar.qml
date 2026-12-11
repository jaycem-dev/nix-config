import QtQuick
import QtQuick.Controls
import Quickshell

import ".."

PanelWindow {
    id: bar

    required property QtObject theme
    required property Brightness brightness

    signal volumeChanged(string message)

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

        SystemControls {
            id: systemControls

            displayBrightness: bar.brightness
            batteryWarningColor: bar.theme.error
            mutedColor: bar.theme.muted
            anchors.right: content.right
            anchors.rightMargin: 8
            anchors.verticalCenter: content.verticalCenter
            onVolumeChanged: message => bar.volumeChanged(message)
        }
    }

    BarHover {
        screen: bar.screen
        barContent: content
        targets: [powerMode, dateTime, idleControl, ...systemControls.hoverTargets]
        background: bar.theme.surface
        borderRadius: bar.theme.borderRadius
    }
}
