{
  imports = [
    ./hypridle.nix
    ./mako.nix
  ];

  services = {
    udiskie.enable = true;
    playerctld.enable = true;
    hyprsunset.enable = true;
    kdeconnect.enable = true;

    syncthing = {
      enable = true;
      guiAddress = "0.0.0.0:8384";
      tray.enable = false;
    };
  };
}
