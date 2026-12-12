{ config, pkgs, ... }:
{
  programs.emacs = {
    enable = true;
    # pure GTK build, runs natively on Wayland
    package = pkgs.emacs-pgtk;

    extraPackages = epkgs: [
      epkgs.evil
      epkgs.magit
      epkgs.projectile
      epkgs.which-key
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
