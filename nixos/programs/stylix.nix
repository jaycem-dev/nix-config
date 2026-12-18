{
  config,
  pkgs,
  inputs,
  lib,
  ...
}:
let
  theme = import (../../home/programs/stylix/themes + "/${config.customSettings.theme.name}.nix");
in
{
  imports = [ inputs.stylix.nixosModules.stylix ];

  options.customSettings.theme = {
    name = lib.mkOption {
      type = lib.types.str;
      default = "catppuccin-mocha";
      description = "Name of the theme file in home/programs/stylix/themes";
    };

    opacity = lib.mkOption {
      type = lib.types.float;
      default = 1.0;
      description = "Opacity applied to applications, terminal, popups and desktop";
    };

    borderRadius = lib.mkOption {
      type = lib.types.int;
      default = 0;
      description = "Border radius in pixels applied to corners across modules";
    };
  };

  config.stylix = {
    enable = true;
    base16Scheme = theme.base16Scheme;
    polarity = theme.polarity;
    image = pkgs.fetchurl { inherit (theme.image) url hash; };

    opacity = {
      applications = config.customSettings.theme.opacity;
      terminal = config.customSettings.theme.opacity;
      popups = config.customSettings.theme.opacity;
      desktop = config.customSettings.theme.opacity;
    };

    icons = {
      enable = true;
      package = pkgs.papirus-icon-theme;
      dark = "Papirus";
      light = "Papirus";
    };

    cursor = {
      name = "Bibata-Modern-Ice";
      package = pkgs.bibata-cursors;
      size = 24;
    };

    fonts = {
      serif = {
        package = pkgs.dejavu_fonts;
        name = "DejaVu Serif";
      };

      sansSerif = {
        package = pkgs.geist-font;
        name = "Geist";
      };

      monospace = {
        package = pkgs.jetbrains-mono;
        name = "JetBrains Mono";
      };

      emoji = {
        package = pkgs.noto-fonts-color-emoji;
        name = "Noto Color Emoji";
      };
    };
  };

  config.home-manager.sharedModules = [
    {
      stylix.targets = {
        neovim.enable = !(theme ? neovim);
        fzf.enable = false; # Environment variables only update on logout.
      };

      # Themes can provide a Neovim colorscheme instead of the Stylix default.
      programs.neovim = lib.optionalAttrs (theme ? neovim) {
        plugins = [ pkgs.vimPlugins.${theme.neovim.plugin} ];
        initLua = theme.neovim.config;
      };
    }
  ];
}
