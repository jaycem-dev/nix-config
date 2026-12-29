pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import Quickshell
import Quickshell.Services.SystemTray
import Quickshell.Widgets

Rectangle {
    id: tray

    required property color fillColor
    required property real borderRadius
    property int horizontalPadding: 8
    readonly property list<Item> hoverTargets: [...iconRow.children].filter(item => item !== icons)

    signal openingMenu()

    visible: icons.count > 0
    implicitWidth: iconRow.implicitWidth + 2 * tray.horizontalPadding
    implicitHeight: iconRow.implicitHeight + 4
    color: tray.fillColor
    radius: tray.borderRadius

    Row {
        id: iconRow

        anchors.centerIn: parent
        spacing: 4

        Repeater {
            id: icons

            model: SystemTray.items

            delegate: IconImage {
                id: trayIcon

                required property SystemTrayItem modelData
                readonly property int hoverCursor: Qt.PointingHandCursor
                property Component hoverContent: Component {
                    Label {
                        text: trayIcon.modelData.title || trayIcon.modelData.tooltipTitle || trayIcon.modelData.id
                    }
                }

                implicitSize: 16
                source: trayIcon.modelData.icon

                QsMenuAnchor {
                    id: trayMenu

                    menu: trayIcon.modelData.menu
                    anchor.item: trayIcon
                    anchor.edges: Edges.Bottom | Edges.Left
                }

                MouseArea {
                    anchors.fill: parent
                    acceptedButtons: Qt.LeftButton | Qt.RightButton
                    cursorShape: trayIcon.hoverCursor

                    onClicked: mouse => {
                        const entry = trayIcon.modelData;
                        if (mouse.button === Qt.LeftButton && !entry.onlyMenu) {
                            entry.activate();
                        } else if (entry.hasMenu) {
                            tray.openingMenu();
                            trayMenu.open();
                        }
                    }
                }
            }
        }
    }
}
