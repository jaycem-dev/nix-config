pragma ComponentBehavior: Bound

import QtQml.Models
import QtQuick
import QtQuick.Controls
import Quickshell
import Quickshell.Wayland

PanelWindow {
    id: popup

    required property Control barContent
    required property list<Item> targets
    required property color background
    required property real borderRadius

    property var currentHandler: null

    anchors.left: true

    margins {
        top: popup.anchors.top ? 2 : 0
        bottom: popup.anchors.bottom ? 2 : 0
        left: {
            const trigger = popup.currentHandler?.modelData;
            if (!trigger)
                return 0;

            const center = trigger.mapToItem(popup.barContent, trigger.width / 2, 0).x;
            const left = Math.round(center - popup.implicitWidth / 2);
            return Math.max(0, Math.min(left, popup.barContent.width - popup.implicitWidth));
        }
    }

    exclusiveZone: 0
    implicitWidth: frame.implicitWidth
    implicitHeight: frame.implicitHeight
    color: "transparent"
    mask: Region {}
    visible: currentHandler !== null
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
    WlrLayershell.namespace: "quickshell-bar-hover"

    BackgroundEffect.blurRegion: Region {
        item: frame.background
        radius: popup.borderRadius
    }

    Instantiator {
        model: popup.targets

        delegate: HoverHandler {
            id: triggerHover

            required property var modelData
            parent: modelData
            enabled: modelData.visible && modelData.hoverContent !== null
            cursorShape: modelData.hoverCursor ?? Qt.ArrowCursor

            onHoveredChanged: {
                if (hovered)
                    popup.currentHandler = triggerHover;
            }
        }
    }

    Timer {
        interval: 180
        running: popup.currentHandler !== null
            && (!popup.currentHandler.hovered || !popup.currentHandler.modelData.visible)
        onTriggered: popup.currentHandler = null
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
            sourceComponent: popup.currentHandler?.modelData.hoverContent ?? null
        }
    }
}
