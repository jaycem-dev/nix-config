{
  polarity = "dark";
  base16Scheme = {
    # Greyscale Ramp
    base00 = "#101010"; # Background
    base01 = "#1c1c1c"; # Lighter background / gutter
    base02 = "#282828"; # Selection / hover
    base03 = "#505050"; # Comments / line numbers
    base04 = "#a0a0a0"; # Dark foreground / muted
    base05 = "#ffffff"; # Default text / variables
    base06 = "#f5f5f5"; # Light foreground
    base07 = "#ffffff"; # Lightest tone

    # Accent Colors
    base08 = "#ff8080"; # Red: errors, deleted, invalid
    base09 = "#ffb170"; # Warm Amber: numbers, constants
    base0A = "#ffcfa8"; # Peach / Soft Orange: classes, types, search
    base0B = "#99ffe4"; # Peppermint: strings, added diff
    base0C = "#7be8d5"; # Mint Cyan: regex, escape chars
    base0D = "#ffc799"; # PRIMARY: functions, headings, active UI borders
    base0E = "#fbadff"; # Lavender: keywords, storage, tags
    base0F = "#ff7300"; # Deep Orange: warnings, delimiters
  };
  image = {
    url = "https://github.com/AngelJumbo/gruvbox-wallpapers/blob/main/wallpapers/photography/forest-2.jpg?raw=true";
    hash = "sha256-RqzCCnn4b5kU7EYgaPF19Gr9I5cZrkEdsTu+wGaaMFI=";
  };
}
