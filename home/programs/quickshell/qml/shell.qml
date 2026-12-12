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

            LazyLoader {
                id: launcherLoader

                AppLauncher {
                    theme: themeLoader.item
                    onDismissed: launcherLoader.active = false
                }
            }

            IpcHandler {
                target: "launcher"

                function toggle(): void {
                    launcherLoader.active = !launcherLoader.active;
                    launcherLoader.item?.open();
                }
            }
        }
    }
}
