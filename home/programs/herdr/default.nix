{ config, pkgs, ... }:
let
  # Herdr watches its config files, so link them to the checkout instead of the
  # store; edits then apply live without a rebuild.
  herdrDir = "${config.home.homeDirectory}/Projects/nix-config/home/programs/herdr";
in
{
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
}
