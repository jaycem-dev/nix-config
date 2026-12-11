{ config, pkgs, ... }:
let
  # Herdr watches its config files, so link them to the checkout instead of the
  # store; edits then apply live without a rebuild.
  herdrDir = "${config.home.homeDirectory}/Projects/nix-config/home/programs/herdr";
in
{
  imports = [ ./theme.nix ];

  home.packages = with pkgs; [
    herdr-desktop
    herdr-core
  ];

  xdg.configFile."herdr-app/settings.json".source =
    config.lib.file.mkOutOfStoreSymlink "${herdrDir}/settings.json";

  xdg.configFile."herdr-app/keys.json".source =
    config.lib.file.mkOutOfStoreSymlink "${herdrDir}/keys.json";

  xdg.configFile."herdr-app/layouts/minimal.json".source =
    config.lib.file.mkOutOfStoreSymlink "${herdrDir}/layouts/minimal.json";

  xdg.configFile."herdr-app/mods/topbar".source =
    config.lib.file.mkOutOfStoreSymlink "${herdrDir}/mods/topbar";

  xdg.configFile."herdr-app/mods/minimal-spaces".source =
    config.lib.file.mkOutOfStoreSymlink "${herdrDir}/mods/minimal-spaces";

  xdg.configFile."herdr-app/mods/minimal-agents".source =
    config.lib.file.mkOutOfStoreSymlink "${herdrDir}/mods/minimal-agents";

  xdg.configFile."herdr-app/mods/minimal-pane".source =
    config.lib.file.mkOutOfStoreSymlink "${herdrDir}/mods/minimal-pane";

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
