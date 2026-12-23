{ pkgs, user, ... }:
let
  zshPluginSources = pkgs.runCommandLocal "zsh-plugin-sources" { } ''
    mkdir -p $out/bin
    ln -s ${pkgs.zsh-autosuggestions}/share/zsh/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh $out/bin/zsh-autosuggestions
    ln -s ${pkgs.zsh-syntax-highlighting}/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh $out/bin/zsh-syntax-highlighting
  '';
in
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
    socat
    bat
    beets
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
    parallel
    playerctl
    ripgrep
    slurp
    starship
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
    zsh-autosuggestions
    zsh-syntax-highlighting
    zshPluginSources
  ];
}
