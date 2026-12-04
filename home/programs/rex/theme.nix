{
  config,
  ...
}:
let
  light = config.stylix.polarity == "light";
in
{
  # Rex Rune reads custom palettes from themes/ beside workspace.json.
  # Select "Stylix" in Settings → Interface → Appearance.
  xdg.configFile."rex-rune/themes/stylix.json".text = builtins.toJSON (
    with config.lib.stylix.colors.withHashtag;
    {
      name = "Stylix";
      appearance = config.stylix.polarity;

      ground = base00;
      surface_raised = base02;
      card = base01;
      sidebar = base01;
      popover = base01;
      ink = base05;
      muted = base04;
      accent = base0D;
      accent2 = base0E;
      live = base0B;
      warning = base0A;
      danger = base08;
      on_accent = if light then base07 else base00;
      terminal_selection = base02;
      border_subtle = base02;
      border_strong = base03;

      terminal = {
        background = base00;
        foreground = base05;
        cursor = base05;
        cursor_text = base00;
        selection_background = base02;
        selection_foreground = base05;
        ansi = [
          base00
          base08
          base0B
          base0A
          base0D
          base0E
          base0C
          base05
          base03
          base08
          base0B
          base0A
          base0D
          base0E
          base0C
          base07
        ];
      };
    }
  );
}
