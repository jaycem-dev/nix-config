{ pkgs, ... }:
{
  programs = {
    virt-manager.enable = true;
    hyprland.enable = true;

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
    herdr-core
    herdr-desktop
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
    udiskie
    vectorcraft
    zapfast
    zed-editor
  ];
}
