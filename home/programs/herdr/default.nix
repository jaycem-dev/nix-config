{ config, pkgs, ... }:
let
  # Herdr watches its keys file, so link it to the checkout instead of the
  # store; edits then apply live without a rebuild.
  herdrDir = "${config.home.homeDirectory}/Projects/nix-config/home/programs/herdr";
in
{
  imports = [ ./theme.nix ];

  programs.herdr = {
    core.enable = true;

    desktop = {
      enable = true;
      mutableSettings = true;
      settings = {
        font = config.stylix.fonts.monospace.name;
        font_ligatures = true;
        theme = "base16";
        telemetry = false;
        sounds.enabled = true;
      };
    };
  };

  xdg.configFile."herdr-app/keys.json".source =
    config.lib.file.mkOutOfStoreSymlink "${herdrDir}/keys.json";

  # Start herdr-core in the background so terminals/agents persist without
  # opening the Herdr app. `herdr-core serve` is the foreground daemon command.
  systemd.user.services.herdr-core = {
    Unit = {
      Description = "Herdr core";
      After = [ "default.target" ];
    };

    Service = {
      ExecStart = "${pkgs.herdr-core}/bin/herdr-core serve";
      Restart = "on-failure";
      RestartSec = 5;
      KillMode = "process";
    };

    Install = {
      WantedBy = [ "default.target" ];
    };
  };
}
