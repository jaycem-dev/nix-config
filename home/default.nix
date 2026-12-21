{
  pkgs,
  user,
  ...
}:
{
  imports = [
    ./programs/desktop-items.nix
  ];

  fonts.fontconfig.enable = true;

  gtk.gtk3.bookmarks = [
    "file:///home/${user}/Projects"
    "file:///home/${user}/Pictures"
    "file:///home/${user}/Music"
    "file:///home/${user}/Documents"
    "file:///home/${user}/Downloads"
  ];

  home = {
    preferXdgDirectories = true;
    username = user;
    homeDirectory = "/home/${user}";
    # don't change this!
    stateVersion = "26.05";
  };

  xdg = {
    userDirs = {
      enable = true;
      createDirectories = true;
    };
    mimeApps = {
      enable = true;
      defaultApplicationPackages = [
        pkgs.imv
        pkgs.mpv
      ];
    };
  };
}
