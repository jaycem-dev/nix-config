{ config, ... }:
let
  fonts = config.stylix.fonts;
in
{
  xdg.dataFile."quickshell/Theme.qml".text = with config.lib.stylix.colors.withHashtag; ''
    import QtQuick

    QtObject {
        readonly property int borderRadius: ${toString config.userSettings.theme.borderRadius}

        readonly property string serifFont: ${builtins.toJSON fonts.serif.name}
        readonly property string sansSerifFont: ${builtins.toJSON fonts.sansSerif.name}
        readonly property string monospaceFont: ${builtins.toJSON fonts.monospace.name}
        readonly property string emojiFont: ${builtins.toJSON fonts.emoji.name}

        readonly property real applicationsFontSize: ${builtins.toJSON fonts.sizes.applications}
        readonly property real desktopFontSize: ${builtins.toJSON fonts.sizes.desktop}
        readonly property real popupsFontSize: ${builtins.toJSON fonts.sizes.popups}
        readonly property real terminalFontSize: ${builtins.toJSON fonts.sizes.terminal}

        readonly property color background: "${base00}"
        readonly property color surface: "${base01}"
        readonly property color selection: "${base02}"
        readonly property color dim: "${base03}"
        readonly property color muted: "${base04}"
        readonly property color foreground: "${base05}"
        readonly property color emphasizedForeground: "${base06}"
        readonly property color inverseBackground: "${base07}"

        readonly property color error: "${base08}"
        readonly property color attention: "${base09}"
        readonly property color warning: "${base0A}"
        readonly property color success: "${base0B}"
        readonly property color info: "${base0C}"
        readonly property color accent: "${base0D}"
        readonly property color secondaryAccent: "${base0E}"
        readonly property color deprecated: "${base0F}"
    }
  '';
}
