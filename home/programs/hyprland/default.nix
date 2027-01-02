{
  config,
  pkgs,
  ...
}:
{
  home.packages = with pkgs; [
    hyprshutdown
  ];

  wayland.windowManager.hyprland = {
    enable = true;
    package = null;
    portalPackage = null;
    systemd.enable = false; # Hyprland 0.57 manages hyprland-session.target itself.
    configType = "lua";
    settings.config.decoration.rounding = 0;
    extraConfig = ''
      require("lua.main")

      hl.window_rule({
        match = { fullscreen = true },
        border_color = "rgb(ff8080)",
      })
    '';
  };

  xdg.configFile."hypr/lua".source =
    config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/Projects/nix-config/home/programs/hyprland/lua";
}
