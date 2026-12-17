{ pkgs, ... }: {
  home.packages = [
    (pkgs.writeShellApplication {
      name = "brightness-osd";
      text = builtins.readFile ./brightness-osd.sh;
      runtimeInputs = with pkgs; [
        brightnessctl
        ddcutil
        libnotify
      ];
    })

    (pkgs.writeShellApplication {
      name = "dmenu-power";
      text = builtins.readFile ./dmenu-power.sh;
      runtimeInputs = with pkgs; [
        fuzzel
        hyprlock
      ];
    })

    (pkgs.writeShellApplication {
      name = "herdr-cli";
      text = builtins.readFile ./herdr-cli.sh;
      runtimeInputs = with pkgs; [
        coreutils
        jq
        util-linux
        herdr-core
        herdr-desktop
      ];
    })

    (pkgs.writeShellApplication {
      name = "kitty-sessions";
      text = builtins.readFile ./kitty-sessions.sh;
      runtimeInputs = with pkgs; [
        coreutils
        fd
        fzf
        git
        jq
        kitty
        libnotify
      ];
    })

    (pkgs.writeShellApplication {
      name = "plex-video-fix";
      text = builtins.readFile ./plex-video-fix.sh;
      runtimeInputs = with pkgs; [
        coreutils
        fd
        ffmpeg
      ];
    })

    (pkgs.writeShellApplication {
      name = "steam-exes";
      text = builtins.readFile ./steam-exes.sh;
      runtimeInputs = with pkgs; [
        coreutils
        fd
        gnused
      ];
    })

    (pkgs.writeShellApplication {
      name = "tmux-sessions";
      text = builtins.readFile ./tmux-sessions.sh;
      runtimeInputs = with pkgs; [
        fd
        fzf
        tmux
      ];
    })

    (pkgs.writeShellApplication {
      name = "volume-osd";
      text = builtins.readFile ./volume-osd.sh;
      runtimeInputs = with pkgs; [
        libnotify
        pulseaudio
        wireplumber
      ];
    })
  ];
}
