{
  config,
  pkgs,
  inputs,
  lib,
  ...
}:
{
  imports = [ inputs.rex.homeManagerModules.default ];

  home.packages = [
    inputs.rex-rune.packages.${pkgs.stdenv.hostPlatform.system}.default
  ];

  programs.rex.enable = true;
  services.rex.enable = true;
  # Needed for Rex's SSH fallback (TERM=xterm-256color outside Rex).
  programs.ssh.enable = true;

  xdg.configFile."rex".source =
    config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/Projects/nix-config/home/programs/rex/lua";

  home.activation.reloadRex = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    command -v rex >/dev/null 2>&1 && rex config reload
  '';
}
