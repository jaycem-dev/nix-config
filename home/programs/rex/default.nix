{
  config,
  pkgs,
  inputs,
  lib,
  ...
}:
{
  home.packages = [
    inputs.rex-rune.packages.${pkgs.stdenv.hostPlatform.system}.default
  ];

  xdg.configFile."rex".source =
    config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/Projects/nix-config/home/programs/rex/lua";

  home.activation.reloadRex = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    command -v rex >/dev/null 2>&1 && rex config reload
  '';
}
