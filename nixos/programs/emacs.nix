{ pkgs, ... }:
{
  environment.systemPackages = [
    # TODO: Move plugin installation to Emacs's built-in package manager.
    ((pkgs.emacsPackagesFor pkgs.emacs-pgtk).emacsWithPackages (epkgs: [
      epkgs.agent-shell
      epkgs.agent-shell-attention
      epkgs.apheleia
      epkgs.colorful-mode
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
    ]))
  ];
}
