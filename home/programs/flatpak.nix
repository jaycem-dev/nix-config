{ inputs, ... }:
{
  imports = [ inputs.nix-flatpak.homeManagerModules.nix-flatpak ];

  services.flatpak = {
    enable = true;
    uninstallUnmanaged = true;
    update.auto.enable = true; # weekly auto updates

    packages = [
      "org.duckstation.DuckStation" # unofficial on flathub
      {
        flatpakref = "https://flatpak.ladybird.org/ladybird.flatpakref";
        sha256 = "11yvglmzxaxzhlkiy2qvybvas2djl8rzzcad1j86dksb528csr3q";
      }
      {
        flatpakref = "https://dl.flatpark.org/com.metrolist.desktop.flatpakref";
        sha256 = "0m0har293z7sj18f98fr6bwvxlg0g5ypzsblhk4l36zkvrpd6fvb";
      }
    ];
  };
}
