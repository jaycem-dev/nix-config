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
        acceptedButtons: Qt.LeftButton
        onTapped: {
            switch (PowerProfiles.profile) {
            case PowerProfile.PowerSaver:
                PowerProfiles.profile = PowerProfile.Balanced;
                break;
            case PowerProfile.Balanced:
                PowerProfiles.profile = PowerProfiles.hasPerformanceProfile
                    ? PowerProfile.Performance : PowerProfile.PowerSaver;
                break;
            default:
                PowerProfiles.profile = PowerProfile.PowerSaver;
            }
        }
    }
}
