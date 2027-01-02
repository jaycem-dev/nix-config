{ config, ... }:
{
  programs.rofi.enable = true;
  programs.fuzzel = {
    enable = true;
    settings = {
      main = {
        terminal = "foot -a '{cmd}' -T '{cmd}' {cmd}";
        width = 30;
        lines = 15;
        line-height = 30;
      };
      border = {
        width = 2;
        radius = config.customSettings.theme.borderRadius;
        selection-radius = config.customSettings.theme.borderRadius;
      };
    };
  };

  stylix.targets.fuzzel.fonts.override = {
    sansSerif = config.stylix.fonts.monospace;
    sizes.popups = config.stylix.fonts.sizes.terminal;
  };
}
