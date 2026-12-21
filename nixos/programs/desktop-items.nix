{ pkgs, ... }:
{
  environment.systemPackages = [
    (pkgs.makeDesktopItem {
      name = "brave-open.spotify.com__-Default";
      desktopName = "Spotify";
      exec = "brave-origin --app=https://open.spotify.com";
      icon = "spotify";
      terminal = false;
    })
    (pkgs.makeDesktopItem {
      name = "brave-mail.proton.me__-Default";
      desktopName = "Proton Mail";
      exec = "brave-origin --app=https://mail.proton.me";
      icon = "proton-mail";
      terminal = false;
    })
    (pkgs.makeDesktopItem {
      name = "brave-drive.proton.me__-Default";
      desktopName = "Proton Drive";
      exec = "brave-origin --app=https://drive.proton.me";
      icon = builtins.fetchurl {
        url = "https://cdn.jsdelivr.net/gh/selfhst/icons/svg/proton-drive.svg";
        sha256 = "sha256-9ADprNlzvqDcsMp4BLm/MRFGyCLtvuEPsHBZARS/agE=";
      };
      terminal = false;
    })
    (pkgs.makeDesktopItem {
      name = "brave-www.youtube.com__-Default";
      desktopName = "YouTube";
      exec = "brave-origin --app=https://www.youtube.com";
      icon = "youtube";
      terminal = false;
    })
    (pkgs.makeDesktopItem {
      name = "bluetui";
      desktopName = "Bluetui (bluetooth settings)";
      exec = "kitty -1 --app-id bluetui bluetui";
      icon = "preferences-bluetooth";
      terminal = false;
    })
    (pkgs.makeDesktopItem {
      name = "impala";
      desktopName = "Impala (wifi settings)";
      exec = "kitty -1 --app-id impala impala";
      icon = "nm-device-wireless";
      terminal = false;
    })
  ];
}
