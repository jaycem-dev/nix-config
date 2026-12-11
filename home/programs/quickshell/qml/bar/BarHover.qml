import QtQuick
import QtQuick.Controls
import Quickshell

PanelWindow {
    id: popup

    required property Control barContent
    required property Item trigger
    required property Component popupContent
    required property color background
    required property real borderRadius

    readonly property bool hovered: triggerHover.hovered || popupHover.hovered

    anchors {
        top: true
        left: true
    }

    margins {
        top: 5
        left: {
            const center = popup.trigger.mapToItem(popup.barContent, popup.trigger.width / 2, 0).x;
            const left = Math.round(center - popup.implicitWidth / 2);
            return Math.max(0, Math.min(left, popup.barContent.width - popup.implicitWidth));
        }
    }

    exclusiveZone: 0
    implicitWidth: frame.implicitWidth
    implicitHeight: frame.implicitHeight
    color: "transparent"
    visible: false

    onHoveredChanged: {
        if (hovered)
            visible = true;
    }

    HoverHandler {
        id: triggerHover
        parent: popup.trigger
    }

    Timer {
        interval: 180
        running: popup.visible && !popup.hovered
        onTriggered: popup.visible = false
    }

    Control {
        id: frame

        anchors.fill: popup.contentItem
        padding: 10
        font: popup.barContent.font
        palette.windowText: popup.barContent.palette.windowText
        palette.text: popup.barContent.palette.windowText

        background: Rectangle {
            color: popup.background
            radius: popup.borderRadius
        }

        contentItem: Loader {
            sourceComponent: popup.popupContent
        }

        HoverHandler {
            id: popupHover
        }
    }
}
