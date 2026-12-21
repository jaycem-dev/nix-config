{ pkgs, user, ... }:
{
  programs = {
    zsh.enable = true;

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
    bat
    bluetui
    brightnessctl
    btop
    ddcutil
    devenv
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
    parallel
    playerctl
    ripgrep
    slurp
    tealdeer
    trash-cli
    unrar
    wiremix
    wl-clipboard
    yazi
    yt-dlp
    zoxide
  ];
}
