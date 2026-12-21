{
  pkgs,
  lib,
  user,
  ...
}:
{
  imports = [ ./stylix.nix ];

  programs = {
    gamemode.enable = true;
    virt-manager.enable = true;
    hyprland.enable = true;
    zsh.enable = true;

    nh = {
      enable = true;
      flake = "/home/${user}/Projects/nix-config";
      clean = {
        enable = true;
        extraArgs = "--keep 2";
      };
    };

    steam = lib.mkIf pkgs.stdenv.hostPlatform.isx86_64 {
      enable = true;
      protontricks.enable = true;
      extraCompatPackages = with pkgs; [ proton-ge-bin ];
    };
  };

  environment.systemPackages = with pkgs; [
    hyprshutdown
    kitty
    noctalia

    # libvirt networking
    dnsmasq
  ];
}
