pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import QtQuick.Effects
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Services.Notifications
import Quickshell.Wayland

PanelWindow {
    id: popup

    required property QtObject theme
    property int gap: 15

    anchors {
        top: true
        right: true
    }

    margins {
        top: popup.gap
        right: popup.gap
    }

    implicitWidth: 350
    implicitHeight: Math.min(stack.implicitHeight, Math.max(1, (screen?.height ?? 720) - 64))
    exclusiveZone: 0
    visible: cards.count > 0
    color: "transparent"
    BackgroundEffect.blurRegion: Region {
        id: cardBlur
    }
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
    WlrLayershell.namespace: "quickshell-notifications"

    NotificationServer {
        id: server

        bodySupported: true
        actionsSupported: true
        imageSupported: true
        onNotification: notification => notification.tracked = true
    }

    IpcHandler {
        target: "notifications"

        function dismiss(): void {
            popup.lastNotification()?.dismiss();
        }

        function activate(): void {
            popup.activateNotification(popup.lastNotification());
        }
    }

    // IPC targets the bottom card in the stack.
    function lastNotification(): Notification {
        const notifications = server.trackedNotifications.values;
        return notifications.length > 0 ? notifications[notifications.length - 1] : null;
    }

    function activateNotification(notification: Notification): void {
        notification?.actions.find(action => action.identifier === "default")?.invoke();
    }

    Flickable {
        id: viewport

        anchors.fill: parent
        contentWidth: width
        contentHeight: stack.implicitHeight
        boundsBehavior: Flickable.StopAtBounds
        clip: true

        Column {
            id: stack

            width: popup.implicitWidth
            spacing: popup.gap

            Repeater {
                id: cards

                model: server.trackedNotifications

                onItemAdded: (_, item) => cardBlur.regions.push(item.blurRegion)
                onItemRemoved: (_, item) => {
                    const remaining = Array.from(cardBlur.regions).filter(region => region !== item.blurRegion);
                    cardBlur.regions.length = 0;
                    cardBlur.regions.push(...remaining);
                }

                delegate: Rectangle {
                    id: card

                    required property Notification modelData
                    readonly property bool critical: modelData?.urgency === NotificationUrgency.Critical
                    // Quickshell exposes the D-Bus timeout in milliseconds.
                    readonly property int timeout: modelData ? (modelData.expireTimeout < 0 ? 5000 : modelData.expireTimeout) : 0
                    readonly property Region blurRegion: Region {
                        y: Math.round(card.y - viewport.contentY)
                        width: card.width
                        height: card.height
                        radius: card.radius
                    }

                    width: stack.width
                    height: content.implicitHeight + 24
                    color: popup.theme.surfaceFill
                    radius: popup.theme.borderRadius
                    border.width: 2
                    border.color: popup.theme.accent

                    TapHandler {
                        acceptedButtons: Qt.LeftButton
                        onTapped: popup.activateNotification(card.modelData)
                    }

                    TapHandler {
                        acceptedButtons: Qt.RightButton
                        onTapped: card.modelData?.dismiss()
                    }

                    Timer {
                        interval: card.timeout
                        running: card.timeout > 0 && !card.critical
                        onTriggered: card.modelData?.expire()
                    }

                    ColumnLayout {
                        id: content

                        anchors {
                            top: parent.top
                            left: parent.left
                            right: parent.right
                            margins: 12
                        }
                        spacing: 8

                        RowLayout {
                            Layout.fillWidth: true
                            visible: appIcon.status === Image.Ready || appName.text.length > 0
                            spacing: 6

                            Image {
                                id: appIcon

                                Layout.preferredWidth: 16
                                Layout.preferredHeight: 16
                                sourceSize.width: 16
                                sourceSize.height: 16
                                fillMode: Image.PreserveAspectFit
                                visible: status === Image.Ready
                                source: {
                                    const icon = card.modelData?.appIcon ?? "";
                                    if (icon.startsWith("file:"))
                                        return icon;
                                    if (icon.startsWith("/"))
                                        return Qt.resolvedUrl(icon);
                                    return icon ? Quickshell.iconPath(icon, true) : "";
                                }
                            }

                            Label {
                                id: appName

                                Layout.fillWidth: true
                                visible: text.length > 0
                                color: popup.theme.muted
                                font.pixelSize: 12
                                textFormat: Text.PlainText
                                wrapMode: Text.Wrap
                                text: card.modelData?.appName ?? ""
                            }
                        }

                        RowLayout {
                            Layout.fillWidth: true
                            visible: attachment.status === Image.Ready
                                || (summary.text.length > 0 && summary.text !== appName.text)
                                || body.text.length > 0
                            spacing: 12

                            Image {
                                id: attachment

                                Layout.alignment: Qt.AlignTop
                                Layout.preferredWidth: 56
                                Layout.preferredHeight: 56
                                sourceSize.width: 56
                                sourceSize.height: 56
                                fillMode: Image.PreserveAspectFit
                                visible: status === Image.Ready
                                source: card.modelData?.image ?? ""
                                layer.enabled: visible && card.radius > 0
                                layer.effect: MultiEffect {
                                    maskEnabled: true
                                    maskSource: Item {
                                        width: attachment.width
                                        height: attachment.height
                                        visible: false
                                        layer.enabled: true

                                        Rectangle {
                                            anchors.centerIn: parent
                                            width: attachment.paintedWidth
                                            height: attachment.paintedHeight
                                            radius: card.radius
                                        }
                                    }
                                }
                            }

                            ColumnLayout {
                                Layout.fillWidth: true
                                Layout.alignment: Qt.AlignTop
                                spacing: 6

                                Label {
                                    id: summary

                                    Layout.fillWidth: true
                                    visible: text.length > 0 && text !== appName.text
                                    color: popup.theme.foreground
                                    font.pixelSize: 16
                                    textFormat: Text.PlainText
                                    wrapMode: Text.Wrap
                                    text: card.modelData?.summary ?? ""
                                }

                                Label {
                                    id: body

                                    Layout.fillWidth: true
                                    visible: text.length > 0
                                    color: popup.theme.foreground
                                    font.pixelSize: 14
                                    textFormat: Text.PlainText
                                    wrapMode: Text.Wrap
                                    text: card.modelData?.body ?? ""
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
