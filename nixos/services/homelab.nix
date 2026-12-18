{
  config,
  user,
  lib,
  ...
}:
{
  options.customSettings.homelab = lib.mkOption {
    type = lib.types.bool;
    default = false;
    description = "Enable the homelab services module";
  };

  config = lib.mkIf config.customSettings.homelab {
    users.groups.media = { };

    services = {
      radarr = {
        enable = true;
        openFirewall = true;
        group = "media";
      };

      sonarr = {
        enable = true;
        openFirewall = true;
        group = "media";
      };

      prowlarr = {
        enable = true;
        openFirewall = true;
      };

      flaresolverr = {
        enable = true;
        openFirewall = true;
      };

      bazarr = {
        enable = true;
        openFirewall = true;
        group = "media";
      };

      seerr = {
        enable = true;
        openFirewall = true;
      };

      qbittorrent = {
        enable = true;
        openFirewall = true;
        group = "media";
      };

      plex = {
        enable = true;
        openFirewall = true;
        group = "media";
      };

      jellyfin = {
        enable = true;
        openFirewall = true;
        group = "media";
      };

      navidrome = {
        enable = true;
        openFirewall = true;

        settings = {
          Address = "0.0.0.0";
          MusicFolder = "/home/${user}/Music";
          DefaultTheme = "Rosé Pine";
          "Subsonic.AppendAlbumVersion" = false;
        };
      };
    };

    systemd = {
      tmpfiles.rules = import ../lib/media-directory-rules.nix { inherit user; };

      services = {
        # Fix RW permissions for media group services
        sonarr.serviceConfig.UMask = lib.mkForce "0002";
        radarr.serviceConfig.UMask = lib.mkForce "0002";
        qbittorrent.serviceConfig.UMask = lib.mkForce "0002";
        bazarr.serviceConfig.UMask = lib.mkForce "0002";
        # allow reading from home dir
        navidrome.serviceConfig.ProtectHome = lib.mkForce "tmpfs";
      };
    };
  };
}
