{ config, ... }:
{
  xdg.configFile."kitty/tab_bar.py".source = ./tab_bar.py;

  programs = {
    kitty = {
      enable = true;
      enableGitIntegration = true;
      quickAccessTerminalConfig.background_opacity = config.stylix.opacity.terminal;

      settings = {
        cursor_trail = 1;
        tab_bar_edge = "top";
        tab_bar_style = "custom";
        tab_fade = "1";
        tab_title_template = "{index} {title}";
        tab_bar_filter = "session:~ or session:^$";
        allow_remote_control = "socket-only";
        enable_audio_bell = false;
        tab_bar_min_tabs = 1;
        update_check_interval = 0;
        background_blur = 1;
      };

      actionAliases = {
        launch_tab = "launch --cwd current --type tab";
        launch_overlay = "launch --cwd current --type overlay";
      };

      keybindings = {
        "kitty_mod+t" = "launch_tab";
        "kitty_mod+g" = "launch_tab --tab-title lazygit --focus-existing=@title lazygit";
        "kitty_mod+a" = "launch_tab --tab-title opencode --focus-existing=@title opencode";
        "ctrl+1" = "goto_tab 1";
        "ctrl+2" = "goto_tab 2";
        "ctrl+3" = "goto_tab 3";
        "ctrl+4" = "goto_tab 4";
        "ctrl+5" = "goto_tab 5";
        "ctrl+6" = "goto_tab 6";
        "ctrl+7" = "goto_tab 7";
        "ctrl+8" = "goto_tab 8";
        "ctrl+9" = "goto_tab 9";
      };
    };
  };
}
