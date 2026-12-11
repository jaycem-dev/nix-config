import QtQuick
import QtQuick.Controls
import Quickshell

PanelWindow {
    id: bar

    required property QtObject theme
    property font defaultFont
    readonly property color accent: theme?.accent ?? contentItem.palette.windowText

    anchors {
        top: true
        left: true
        right: true
    }

    implicitHeight: 25
    visible: bar.theme !== null
    color: bar.theme?.background ?? "transparent"

    Control {
        id: content

        anchors.fill: bar.contentItem
        font.family: bar.theme?.sansSerifFont ?? bar.defaultFont.family
        font.pointSize: bar.theme?.desktopFontSize ?? bar.defaultFont.pointSize

        Workspaces {
            anchors.left: content.left
            anchors.leftMargin: 8
            anchors.verticalCenter: content.verticalCenter
            accent: bar.accent
        }

        DateTime {
            id: dateTime

            anchors.centerIn: content
            accent: bar.accent
        }

        SystemControls {
            id: systemControls

            anchors.right: content.right
            anchors.rightMargin: 8
            anchors.verticalCenter: content.verticalCenter
        }
    }

    BarHover {
        screen: bar.screen
        barContent: content
        targets: [dateTime, ...systemControls.hoverTargets]
        background: bar.theme?.surface ?? bar.color
        borderRadius: bar.theme?.borderRadius ?? 0
    }
}
