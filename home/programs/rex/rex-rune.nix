{
  config,
  pkgs,
  inputs,
  ...
}:
{
  imports = [ ./theme.nix ];

  config = {
    home.packages = [
      inputs.rex-rune.packages.${pkgs.stdenv.hostPlatform.system}.default
    ];

    # Rex Rune writes workspace.json; link to the checkout instead of the
    # read-only store. App-written files persist in the repo.
    xdg.configFile."rex-rune/workspace.json".source =
      config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/Projects/nix-config/home/programs/rex/rex-rune.json";
  };
}
