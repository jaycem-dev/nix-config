import QtCore
import QtQuick
import Quickshell

import "bar"

ShellRoot {
    Loader {
        id: themeLoader
        source: StandardPaths.writableLocation(StandardPaths.GenericDataLocation) + "/quickshell/Theme.qml"
    }

    Loader {
        active: themeLoader.status === Loader.Ready

        sourceComponent: Bar {
            theme: themeLoader.item
        }
    }
}
