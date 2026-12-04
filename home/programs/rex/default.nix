{
  config,
  inputs,
  lib,
  ...
}:
{
  imports = [
    inputs.rex.homeManagerModules.default
    ./rex-rune.nix
  ];

  config = {
    programs.rex.enable = true;
    services.rex.enable = true;
    # Needed for Rex's SSH fallback (TERM=xterm-256color outside Rex).
    programs.ssh.enable = true;

    xdg.configFile = {
      "rex/init.lua".source = ./lua/init.lua;
      "rex/sessionizer.lua".source = ./lua/sessionizer.lua;
      "rex/toggle_app.lua".source = ./lua/toggle_app.lua;
      # Hosts this server advertises. A host can override this with its own
      # hosts.lua; the default declares none.
      "rex/hosts.lua".source = lib.mkDefault ./lua/hosts.lua;
    };

    # Apply the new host list to a running server without starting one.
    home.activation.rexConfigReload = lib.hm.dag.entryAfter [ "linkGeneration" ] ''
      ${config.services.rex.package}/bin/rex --autostart=false config reload >/dev/null 2>&1 || true
    '';
  };
}
