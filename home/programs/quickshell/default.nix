{ config, pkgs, ... }:
{
  imports = [ ./theme.nix ];

  home.packages = [ pkgs.pulseaudio ];

  programs.quickshell = {
    enable = true;
    systemd.enable = true;
    activeConfig = "custom";
    configs.custom = config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/Projects/nix-config/home/programs/quickshell/qml";
  };
}
