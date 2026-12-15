pragma Singleton

import QtQuick
import Quickshell

Singleton {
    // The Nix quickshell wrapper exports private Qt paths. Spawned desktop
    // applications should see the session environment, not the shell's wrapper
    // environment.
    readonly property var cleanEnvironment: ({
        NIXPKGS_QT6_QML_IMPORT_PATH: null,
        QT_PLUGIN_PATH: null
    })

    function launch(entry): void {
        Quickshell.execDetached({
            command: entry.command,
            workingDirectory: entry.workingDirectory || Quickshell.env("HOME"),
            environment: cleanEnvironment
        });
    }
}
