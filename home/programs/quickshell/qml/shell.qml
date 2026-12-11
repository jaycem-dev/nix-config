import QtCore
import QtQuick
import Quickshell

import "bar"

ShellRoot {
    Loader {
        id: themeLoader
        source: StandardPaths.writableLocation(StandardPaths.GenericDataLocation) + "/quickshell/Theme.qml"
    }

    Bar {
        theme: themeLoader.item
        contentItem.palette.windowText: themeLoader.item?.foreground ?? "white"
    }
}
