{
  services = {
    kdeconnect.enable = true;
    hyprpolkitagent.enable = true;

    hyprsunset = {
      enable = true;
      extraArgs = [ "--identity" ];
    };
  };
}
