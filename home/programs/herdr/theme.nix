{ config, ... }:
let
  c = config.lib.stylix.colors.withHashtag;
in
{
  xdg.configFile."herdr-app/themes/base16.json".text = builtins.toJSON {
    colors = {
      chrome = c.base00;
      raised = c.base01;
      selected = c.base02;
      hover = c.base01;
      foreground = c.base05;
      muted = c.base04;
      dim = c.base03;
      accent = c.base0D;
      accent_foreground = c.base00;
    };

    background = c.base00;
    foreground = c.base05;
    selection = c.base02;
    cursor = c.base05;

    ansi = [
      c.base00
      c.base08
      c.base0B
      c.base0A
      c.base0D
      c.base0E
      c.base0C
      c.base05
      c.base03
      c.base08
      c.base0B
      c.base0A
      c.base0D
      c.base0E
      c.base0C
      c.base07
    ];
  };
}
