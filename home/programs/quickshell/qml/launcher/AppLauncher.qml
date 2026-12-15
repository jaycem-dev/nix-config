pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland

import "../services"

PanelWindow {
    id: launcher

    required property QtObject theme
    required property LauncherApps catalog
    signal dismissed()

    visible: false
    implicitWidth: 500
    implicitHeight: 700
    color: "transparent"
    BackgroundEffect.blurRegion: Region {
        item: panel
        radius: panel.radius
    }
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
    WlrLayershell.namespace: "quickshell-launcher"

    function open(): void {
        launcher.screen = Quickshell.screens.find(screen => screen.name === Hyprland.focusedMonitor?.name) ?? null;
        launcher.visible = true;
        search.forceActiveFocus();
    }

    function launch(app: DesktopEntry): void {
        if (app) {
            ShellExec.launch(app);
            launcher.dismissed();
        }
    }

    Rectangle {
        id: panel

        anchors.fill: parent
        color: launcher.theme.backgroundFill
        radius: launcher.theme.borderRadius
        border.width: 2
        border.color: launcher.theme.accent

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 12
            spacing: 6

            TextField {
                id: search

                Layout.fillWidth: true
                placeholderText: "Search apps"
                font.family: "monospace"
                font.pointSize: 12
                color: launcher.theme.foreground
                placeholderTextColor: launcher.theme.muted
                selectedTextColor: launcher.theme.foreground
                selectionColor: launcher.theme.selection
                selectByMouse: true

                background: Rectangle {
                    color: launcher.theme.surface
                    radius: launcher.theme.borderRadius
                }

                onTextChanged: {
                    launcher.catalog.query = text;
                    results.currentIndex = 0;
                }
                onAccepted: launcher.launch(results.currentItem?.modelData?.app ?? null)
                Keys.onEscapePressed: launcher.dismissed()
                Keys.onUpPressed: results.moveSelection(-1)
                Keys.onDownPressed: results.moveSelection(1)
            }

            ListView {
                id: results

                Layout.fillWidth: true
                Layout.fillHeight: true
                clip: true
                reuseItems: true
                highlightMoveDuration: 0

                function moveSelection(step: int): void {
                    if (step < 0)
                        decrementCurrentIndex();
                    else
                        incrementCurrentIndex();

                    if (currentIndex >= 0)
                        positionViewAtIndex(currentIndex, ListView.Contain);
                }

                model: launcher.catalog

                delegate: ItemDelegate {
                    required property var modelData

                    width: results.width
                    highlighted: ListView.isCurrentItem
                    text: modelData.name
                    icon.source: launcher.catalog.iconSource(modelData.app.icon)
                    icon.color: "transparent"
                    font.family: search.font.family
                    font.pointSize: search.font.pointSize
                    palette.text: launcher.theme.foreground
                    palette.highlightedText: launcher.theme.foreground
                    focusPolicy: Qt.NoFocus

                    background: Rectangle {
                        color: parent.highlighted || parent.hovered ? launcher.theme.selection : "transparent"
                        radius: launcher.theme.borderRadius
                    }

                    onClicked: launcher.launch(modelData.app)
                }
            }
        }
    }
}
