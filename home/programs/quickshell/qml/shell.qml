import QtCore
import QtQuick
import Quickshell
import Quickshell.Io

import "bar"
import "launcher"

ShellRoot {
    Loader {
        id: themeLoader
        source: StandardPaths.writableLocation(StandardPaths.GenericDataLocation) + "/quickshell/Theme.qml"
    }

    Loader {
        active: themeLoader.status === Loader.Ready

        sourceComponent: Scope {
            Bar {
                theme: themeLoader.item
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
