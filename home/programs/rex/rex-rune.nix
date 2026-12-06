{
  config,
  pkgs,
  inputs,
  lib,
  ...
}:
let
  # Seed for ~/.config/rex-rune/workspace.json; Rex Rune rewrites it at
  # runtime, so it's copied writable rather than linked into the store.
  workspace = {
    chrome_theme = "custom:stylix";
    font_family = "Geist Mono";
    font_size = 14.0;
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

  # Rex Rune writes workspace.json, so seed a writable copy instead of
  # linking it (read-only store or into this repo). App-written changes
  # stay in ~/.config and are left alone on rebuilds.
  home.activation.rexRuneWorkspace = lib.hm.dag.entryAfter [ "linkGeneration" ] ''
    target="${config.xdg.configHome}/rex-rune/workspace.json"
    if [ -L "$target" ]; then
      run rm -f "$target"
    fi
    if [ ! -e "$target" ]; then
      run install -Dm644 ${workspaceSeed} "$target"
    fi
  '';
}
