{
  pkgs,
  lib,
  ...
}:
{
  imports = [
    ./cli.nix
    ./stylix.nix
  ];

  programs = {
    gamemode.enable = true;
    virt-manager.enable = true;
    hyprland.enable = true;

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
