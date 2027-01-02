{ pkgs, ... }:
{
  programs = {
    virt-manager.enable = true;
    hyprland.enable = true;

    brave = {
      package = pkgs.brave-origin;
      enable = true;
      extensions = [
        "ghmbeldphafepmbegfdlkpapadhbakde" # protonpass
        "eimadpbcbfnmbkopoojfekhnkhdbieeh" # dark reader
        "mnjggcdmjocbbbhaepdhchncahnbgone" # sponsorblock
      ];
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
    awww
    dnsmasq # libvirt networking
    emacs-pgtk
    ente-desktop
    file-roller # archive manager used by thunar-archive-plugin
    freetube
    fuzzel
    hyprpolkitagent
    hyprshutdown
    hyprsunset
    imv
    jellyfin-desktop
    kitty
    # libreoffice
    localsend
    lollypop
    mako
    moonlight-qt
    mpv
    nicotine-plus
    nwg-look
    pavucontrol
    photocraft
    proton-vpn
    qalculate-gtk
    seahorse
    signal-desktop
    transmission_4-gtk
    udiskie
    vectorcraft
    waybar
    zapfast
    zed-editor
  ];
}
