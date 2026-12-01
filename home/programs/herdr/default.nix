{ pkgs, ... }:
let
  jsonFormat = pkgs.formats.json { };

  settings = {
    sounds.enabled = true;
    font_ligatures = true;
    font = "Geist Mono";
    telemetry = false;
  };

  minimalLayout = builtins.fromJSON (builtins.readFile ./layouts/minimal.json);
in
{
  home.packages = with pkgs; [
    herdr-desktop
    herdr-core
  ];

  xdg.configFile."herdr-app/settings.json".source =
    jsonFormat.generate "herdr-settings.json" settings;

  xdg.configFile."herdr-app/layouts/minimal.json".source =
    jsonFormat.generate "herdr-minimal-layout.json" minimalLayout;
}
