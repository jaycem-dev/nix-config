{
  imports = [
    ./hypridle.nix
    ./mako.nix
  ];

  services = {
    awww.enable = true;
    udiskie.enable = true;
    playerctld.enable = true;
    kdeconnect.enable = true;
    hyprpolkitagent.enable = true;

    hyprsunset = {
      enable = true;
      extraArgs = [ "--identity" ];
    };

    syncthing = {
      enable = true;
      guiAddress = "0.0.0.0:8384";
      tray.enable = false;
    };
  };
}
