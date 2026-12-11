{ pkgs, ... }:
{
  programs.emacs = {
    enable = true;
    # pure GTK build, runs natively on Wayland
    package = pkgs.emacs-pgtk;
  };

  services.emacs = {
    enable = true;
    # start after the compositor has exported WAYLAND_DISPLAY
    startWithUserSession = "graphical";
  };
}
