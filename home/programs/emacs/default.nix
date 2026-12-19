{
  config,
  lib,
  pkgs,
  ...
}:
let
  emacsBin = "${config.programs.emacs.finalPackage}/bin";
in
{
  programs.emacs = {
    enable = true;
    # pure GTK build, runs natively on Wayland
    package = pkgs.emacs-pgtk;

    extraPackages = epkgs: [
      epkgs.agent-shell
      epkgs.agent-shell-attention
      epkgs.apheleia
      epkgs.colorful-mode
      epkgs.consult
      epkgs.corfu
      epkgs.doom-modeline
      epkgs.elfeed
      epkgs.evil
      epkgs.evil-collection
      epkgs.ghostel
      epkgs.evil-ghostel
      epkgs.magit
      epkgs.forge
      epkgs.nerd-icons-dired
      epkgs.nix-ts-mode
      epkgs.orderless
      epkgs.treesit-grammars.with-all-grammars
    ];
  };

  xdg.configFile."emacs".source =
    config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/Projects/nix-config/home/programs/emacs/el";

  # TODO: simplify this mess
  # Read the new generation's palette and update the active theme in place.
  home.activation.reloadEmacsTheme = lib.mkIf config.stylix.targets.emacs.enable (
    lib.hm.dag.entryAfter [ "writeBoundary" ] ''
      if [[ ! -v DRY_RUN ]]; then
        if ! emacsThemeReload="$(
          ${emacsBin}/emacs --batch --quick --eval '
            (progn
              (require (quote base16-stylix-theme))
              (prin1
               `(progn
                  (require (quote base16-stylix-theme))
                  (base16-theme-define (quote base16-stylix) (quote ,base16-stylix-theme-colors))
                  (enable-theme (quote base16-stylix))
                  (setq base16-stylix-theme-colors (quote ,base16-stylix-theme-colors)))))'
        )" || ! ${emacsBin}/emacsclient --alternate-editor=${pkgs.coreutils}/bin/true --eval "$emacsThemeReload" >/dev/null; then
          printf '%s\n' 'Could not reload the Stylix theme in the running Emacs daemon.' >&2
        fi
      fi
    ''
  );

  services.emacs = {
    enable = true;
    # start after the compositor has exported WAYLAND_DISPLAY
    startWithUserSession = "graphical";
  };
}
