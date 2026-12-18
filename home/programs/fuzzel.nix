{ config, osConfig, ... }:
{
    programs.fuzzel = {
        enable = true;
        settings = {
            main = {
                terminal = "foot -a '{cmd}' -T '{cmd}' {cmd}";
                width = 40;
                lines = 20;
                line-height = 20;
            };
            border = {
                width = 2;
                radius = osConfig.customSettings.theme.borderRadius;
                selection-radius = osConfig.customSettings.theme.borderRadius;
            };
        };
    };

    stylix.targets.fuzzel.fonts.override = {
        sansSerif = config.stylix.fonts.monospace;
        sizes.popups = config.stylix.fonts.sizes.terminal;
    };
}
