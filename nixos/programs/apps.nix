{ pkgs, lib, ... }:
{
  programs = {
    gamemode.enable = true;
    virt-manager.enable = true;
    hyprland.enable = true;

    steam = lib.mkIf pkgs.stdenv.hostPlatform.isx86_64 {
      enable = true;
      protontricks.enable = true;
      extraCompatPackages = with pkgs; [ proton-ge-bin ];
    };

    thunar = {
      enable = true;
      plugins = with pkgs; [
        thunar-archive-plugin
        thunar-volman
      ];
    };
  };

  environment.systemPackages = with pkgs; [
    anki
    anomaly-hex
    dnsmasq # libvirt networking
    ente-desktop
    file-roller # archive manager used by thunar-archive-plugin
    foot
    freetube
    hyprshutdown
    imv
    jellyfin-desktop
    kitty
    # libreoffice
    localsend
    lollypop
    moonlight-qt
    mpv
    nicotine-plus
    noctalia
    pavucontrol
    photocraft
    proton-vpn
    qalculate-gtk
    seahorse
    signal-desktop
    transmission_4-gtk
    vectorcraft
    zapfast
    zed-editor
  ];
}
