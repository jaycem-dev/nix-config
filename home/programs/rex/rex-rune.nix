{
  config,
  pkgs,
  inputs,
  lib,
  ...
}:
let
  # Source of truth for ~/.config/rex-rune/workspace.json; Rex Rune
  # rewrites it at runtime, so it's copied writable rather than linked
  # into the store.
  workspace = {
    chrome_theme = "custom:stylix";
    font_family = config.stylix.fonts.monospace.name;
    font_size = config.stylix.fonts.sizes.terminal;
    font_size_unit = "pt";
    pane_padding = 5.0;
    pane_density = "compact";
    prompt_cancel_cooldown = false;
    notifications.play_sounds = true;
    terminal_theme = "follow_chrome";
    vertical_tabs = false;

    interface = {
      pane_padding_vertical = 2;
      close_confirm = "never";
      tab_numbers = true;
    };

    terminal = {
      copy_on_selection = true;
    };

    hosts = [
      {
        collapsed = false;
        endpoint = "unix:///run/user/1000/rex/server.sock";
        label = "local";
        remote_control = true;
      }
    ];

  };
  workspaceSeed = pkgs.writeText "rex-rune-workspace.json" (builtins.toJSON workspace);
in
{
  imports = [ ./theme.nix ];

  home.packages = [
    inputs.rex-rune.packages.${pkgs.stdenv.hostPlatform.system}.default
  ];

  # Rex Rune writes workspace.json at runtime, so keep a writable copy
  # rather than linking it (read-only store or into this repo). The Nix
  # config is authoritative: every rebuild overwrites app-written changes.
  home.activation.rexRuneWorkspace = lib.hm.dag.entryAfter [ "linkGeneration" ] ''
    run install -Dm644 ${workspaceSeed} ${config.xdg.configHome}/rex-rune/workspace.json
  '';
}
