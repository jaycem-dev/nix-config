import QtQuick
import QtQuick.Controls
import Quickshell

PanelWindow {
    id: bar

    required property QtObject theme
    property font defaultFont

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
            accent: bar.theme?.accent ?? bar.contentItem.palette.windowText
        }
    }
}
