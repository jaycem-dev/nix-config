{
  config,
  pkgs,
  ...
}:
{
  # default stylix theme is harder to reload on switch
  stylix.targets.emacs.enable = false;

  programs.emacs = {
    extraPackages = epkgs: [ epkgs.base16-theme ];
    extraConfig = with config.stylix; ''
      (add-to-list 'default-frame-alist '(alpha-background . ${
        toString (builtins.ceil (opacity.applications * 100))
      }))
      (set-face-attribute 'default nil :font
                          (font-spec :family ${builtins.toJSON fonts.monospace.name}
                                     :size ${toString (fonts.sizes.terminal * 1.0)}))
      (add-to-list 'custom-theme-load-path ${builtins.toJSON "${config.xdg.dataHome}/emacs/themes/"})
      (load-theme 'base16-stylix t)
    '';
  };

  xdg.dataFile."emacs/themes/base16-stylix-theme.el" = {
    text = with config.lib.stylix.colors.withHashtag; ''
      ;;; -*- lexical-binding: t; -*-
      (deftheme base16-stylix)
      (require 'base16-theme)

      (let ((colors '(:base00 "${base00}" :base01 "${base01}" :base02 "${base02}" :base03 "${base03}"
                      :base04 "${base04}" :base05 "${base05}" :base06 "${base06}" :base07 "${base07}"
                      :base08 "${base08}" :base09 "${base09}" :base0A "${base0A}" :base0B "${base0B}"
                      :base0C "${base0C}" :base0D "${base0D}" :base0E "${base0E}" :base0F "${base0F}"))
            (base16-theme-256-color-source 'colors))
        (base16-theme-define 'base16-stylix colors)
        (base16-theme-set-faces
         'base16-stylix colors
         '((icomplete-selected-match :foreground base05 :background base02 :weight bold))))

      (provide-theme 'base16-stylix)
    '';

    onChange = ''
      ${config.programs.emacs.finalPackage}/bin/emacsclient --alternate-editor=${pkgs.coreutils}/bin/true \
        --eval "(load-theme 'base16-stylix t)" >/dev/null \
        || printf '%s\n' 'Could not reload the Stylix theme in the running Emacs daemon.' >&2
    '';
  };
}
