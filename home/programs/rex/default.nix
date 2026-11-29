{
  config,
  pkgs,
  inputs,
  ...
}:
{
  home.packages = [
    inputs.rex-rune.packages.${pkgs.stdenv.hostPlatform.system}.default
  ];

  xdg.configFile."rex/init.lua".source =
    config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/Projects/nix-config/home/programs/rex/init.lua";
}
