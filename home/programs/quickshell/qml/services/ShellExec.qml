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
        // Detaching alone leaves the app in quickshell.service's cgroup.
        Quickshell.execDetached({
            command: ["systemd-run", "--user", "--scope", "--quiet", "--expand-environment=no", "--", ...entry.command],
            workingDirectory: entry.workingDirectory || Quickshell.env("HOME"),
            environment: cleanEnvironment
        });
    }
}
