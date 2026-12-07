{
  inputs,
  config,
  pkgs,
  ...
}:
let
  skills = {
    caveman = "${inputs.caveman}/skills/caveman";
  };

  # OpenCode does not report its session to the terminal yet, so Rex cannot
  # resume it. This plugin implements the program side of OSC 7577.
  # TODO: remove when https://github.com/anomalyco/opencode/pull/66586 lands.
  opencodeOsc7577 = pkgs.fetchFromGitHub {
    owner = "oriori1703";
    repo = "opencode-osc7577";
    rev = "eb9d782983dce1c12092ad17e640bc05c6632b41";
    hash = "sha256-shWQIW0iR2uS2y9snyE+caCInc+mozo5ETsGwEUBSfs=";
  };
in
{
  stylix.targets.opencode.enable = false;

  programs = {
    antigravity-cli = {
      enable = true;
      mutableSettings = true;
      inherit skills;
      permissions = {
        allow = [
          "read_file(/nix/store)"
          "read_file(/tmp)"
          "read_file(~/.config)"
        ];
        deny = [
          "write_file(/nix/store)"
        ];
        ask = [
          "write_file(~/.config)"
        ];
      };
      settings = {
        privacy.usageStatisticsEnabled = false;
        telemetry.enabled = false;
      };
    };
    codex = {
      enable = true;
      mutableSettings = true;
      inherit skills;
      settings = {
        analytics.enabled = false;
        default_permissions = "mine";
        permissions.mine = {
          extends = ":workspace";
          filesystem = {
            "/nix/store" = "read";
            "/tmp" = "read";
            "${config.xdg.configHome}" = "read";
          };
        };
      };
    };

    opencode = {
      enable = true;
      inherit skills;
      mutableSettings = true;
      cli = {
        theme.name = "system";
        attention.notifications = true;
      };
      settings = {
        plugins = [ "${opencodeOsc7577}" ];
        permission = {
          external_directory = {
            "/nix/store/**" = "allow";
            "/tmp/**" = "allow";
            "~/.config/**" = "allow";
          };
          edit = {
            "/nix/store/**" = "deny";
            "~/.config/**" = "ask";
          };
        };
      };
    };
  };
}
