{ pkgs, user, ... }:
{
  programs = {
    fish.enable = true;

    nh = {
      enable = true;
      flake = "/home/${user}/Projects/nix-config";
      clean = {
        enable = true;
        extraArgs = "--keep 2";
      };
    };
  };

  environment.systemPackages = with pkgs; [
    socat
    localsend-cli
    bat
    beets
    stow
    bluetui
    brightnessctl
    btop
    carapace
    ddcutil
    eza
    exfatprogs
    fastfetch
    fd
    ffmpeg
    fwupd
    fzf
    grim
    imagemagick
    impala
    jq
    libnotify
    mupdf
    parallel
    playerctl
    ripgrep
    slurp
    tealdeer
    tmux
    trash-cli
    unrar
    wiremix
    wl-clipboard
    xdg-user-dirs
    yazi
    yt-dlp
    zoxide
  ];
}
