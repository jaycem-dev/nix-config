{ config, lib, ... }:
{
  imports = [ ./theme.nix ];

  programs.quickshell = {
    enable = true;
    systemd.enable = true;
    activeConfig = "custom";
    configs.custom = config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/Projects/nix-config/home/programs/quickshell/qml";
  };

  # Theme.qml is generated from theme.nix outside of the watched config
  # directory, so ask a running instance to reload after it is updated.
  home.activation.reloadQuickshell = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    run ${lib.getExe' config.programs.quickshell.package "qs"} -c ${config.programs.quickshell.activeConfig} ipc call shell reload >/dev/null 2>&1 || true
  '';
}
