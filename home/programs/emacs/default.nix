{
  config,
  pkgs,
  ...
}:
{
  imports = [ ./theme.nix ];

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

  services.emacs = {
    enable = true;
    # start after the compositor has exported WAYLAND_DISPLAY
    startWithUserSession = "graphical";
  };
}
