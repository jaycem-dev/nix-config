{
  config,
  lib,
  user,
  pkgs,
  ...
}:
{
  imports = [
    ./dns.nix
    ./homelab.nix
    ./keyd.nix
  ];

  services = {
    userdbd.enable = lib.mkForce false; # avoids systemd's age verification change
    gvfs.enable = true;
    udisks2.enable = true; # this is necessary for udiskie to work
    hardware.openrgb.enable = true;
    tumbler.enable = true; # thumbnails
    gnome.gnome-keyring.enable = true;
    tailscale.enable = true;
    playerctld.enable = true;

    syncthing = {
      enable = true;
      inherit user;
      group = config.users.users.${user}.group;
      dataDir = config.users.users.${user}.home;
      # Reuse the state from the Home Manager service.
      configDir = "${config.services.syncthing.dataDir}/.local/state/syncthing";
      guiAddress = "0.0.0.0:8384";
    };

    xserver.xkb = {
      layout = "us";
      variant = "colemak_dh_iso";
    };

    greetd = {
      enable = true;
      useTextGreeter = true;
      settings = {
        default_session = {
          user = "greeter";
          command = "${lib.getExe' pkgs.tuigreet "tuigreet"} --remember";
        };
        # autologin
        initial_session = {
          user = user;
          command = lib.getExe' pkgs.hyprland "start-hyprland";
        };
      };
    };

    openssh = {
      enable = true;
      startWhenNeeded = true;
    };

    # Power management with profiles
    tuned = {
      enable = true;
      settings.dynamic_tuning = true;
    };
  };

  # don't try to unlock keyring on login since we use autologin
  # this should stop the automatic creation of new empty vaults
  # TODO: check a keyring alternative
  security.pam.services.login.enableGnomeKeyring = lib.mkForce false;
}
