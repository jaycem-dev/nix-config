//@ pragma UseQApplication

import QtCore
import QtQuick
import Quickshell
import Quickshell.Io

import "bar"
import "launcher"
import "notifications"
import "osd"
import "services"

ShellRoot {
    Loader {
        id: themeLoader
        source: StandardPaths.writableLocation(StandardPaths.GenericDataLocation) + "/quickshell/Theme.qml"
    }

    Loader {
        active: themeLoader.status === Loader.Ready

        sourceComponent: Scope {
            // Load Desktop entries at the start
            QtObject {
                readonly property var desktopApplicationModel: DesktopEntries.applications
            }

            Brightness {
                id: brightnessService

                onLevelChanged: percentage => osd.present(brightnessService.icon, percentage)
            }

            Bar {
                id: bar

                theme: themeLoader.item
                brightness: brightnessService
                onVolumeChanged: (icon, percentage) => osd.present(icon, percentage)
            }

            OsdPopup {
                id: osd

                theme: themeLoader.item
                screen: bar.screen
            }

            NotificationPopups {
                theme: themeLoader.item
                screen: bar.screen
            }

            LauncherApps {
                id: launcherApps
            }

            LazyLoader {
                id: launcherLoader

                function close(): void {
                    active = false;
                    launcherApps.query = "";
                }

                AppLauncher {
                    theme: themeLoader.item
                    catalog: launcherApps
                    onDismissed: launcherLoader.close()
                }
            }

            IpcHandler {
                target: "shell"

                function reload(): void {
                    Quickshell.reload(true);
                }
            }

            IpcHandler {
                target: "launcher"

                function toggle(): void {
                    if (launcherLoader.active) {
                        launcherLoader.close();
                        return;
                    }

                    launcherApps.populated = true;
                    launcherLoader.active = true;
                    launcherLoader.item?.open();
                }
            }
        }
    }
}
