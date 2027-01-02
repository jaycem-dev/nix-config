{ config, ... }:
{
  programs = {
    foot.enable = true;

    kitty = {
      enable = true;
      quickAccessTerminalConfig.background_opacity = config.stylix.opacity.terminal;
      actionAliases.launch_tab = "launch --cwd current --type tab";
      keybindings."kitty_mod+t" = "launch_tab";

      settings = {
        cursor_trail = 1;
        enable_audio_bell = false;
        update_check_interval = 0;
        background_blur = 1;
      };
    };
  };
}
