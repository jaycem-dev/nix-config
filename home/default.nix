{
  pkgs,
  user,
  ...
}:
{
  imports = [
    ./programs
    ./services
    ./scripts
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
    sessionPath = [ "$HOME/.local/bin" ];
    # don't change this!
    stateVersion = "26.05";

    pointerCursor = {
      enable = true;
      name = "Bibata-Modern-Ice";
      package = pkgs.bibata-cursors;
      size = 24;
    };
  };

  xdg = {
    localBinInPath = true;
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
