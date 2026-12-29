import QtQuick
import QtQuick.Controls
import Quickshell.Services.UPower

Label {
    readonly property int hoverCursor: Qt.PointingHandCursor
    property Component hoverContent: Component {
        Label {
            text: PowerProfile.toString(PowerProfiles.profile)
        }
    }

    font.family: "Symbols Nerd Font Mono"
    text: {
        switch (PowerProfiles.profile) {
        case PowerProfile.PowerSaver: return "󰌪";
        case PowerProfile.Performance: return "󰓅";
        default: return "󰾅";
        }
    }

    TapHandler {
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        onTapped: (eventPoint, button) => {
            const profiles = [PowerProfile.PowerSaver, PowerProfile.Balanced];
            if (PowerProfiles.hasPerformanceProfile)
                profiles.push(PowerProfile.Performance);

            const index = profiles.indexOf(PowerProfiles.profile);
            if (index === -1) {
                PowerProfiles.profile = PowerProfile.PowerSaver;
                return;
            }

            const step = button === Qt.RightButton ? -1 : 1;
            PowerProfiles.profile = profiles[(index + step + profiles.length) % profiles.length];
        }
    }
}
