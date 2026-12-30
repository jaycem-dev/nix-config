{
  config,
  lib,
  ...
}:
{
  stylix.targets.waybar.addCss = false;

  programs.waybar = {
    enable = true;
    systemd.enable = true;
    settings.mainBar = with config.lib.stylix.colors.withHashtag; {
      layer = "top";
      position = "bottom";
      spacing = 15;
      height = 25;
      blur = true;
      privacy.icon-spacing = 10;
      tray.spacing = 10;

      modules-left = [
        "clock"
        "tray"
      ];

      modules-center = [
        "hyprland/workspaces"
      ];

      modules-right = [
        "power-profiles-daemon"
        "idle_inhibitor"
        "privacy"

        "network"
        "bluetooth"
        "pulseaudio"
        "battery"

      ];

      "hyprland/workspaces" = {
        show-special = true;
        persistent-workspaces."*" = 9;
      };

      clock = {
        format = "{:%a %d, %H:%M}";
        tooltip-format = "<tt>{calendar}</tt>";
        calendar = {
          mode = "month";
          on-scroll = 1;
          first-day-of-week = 1; # monday
          format = {
            months = "<span color='${base0D}'><b>{}</b></span>";
            weekdays = "<span color='${base0C}'><b>{}</b></span>";
            today = "<span color='${base0A}'><b><u>{}</u></b></span>";
          };
        };
        actions = {
          on-click-right = "mode";
          on-scroll-up = "shift_up";
          on-scroll-down = "shift_down";
        };
        on-click = "brave-origin --app=https://calendar.proton.me";
      };

      power-profiles-daemon = {
        format = "{icon}";
        format-icons = {
          performance = "󰓅";
          balanced = "󰗑";
          power-saver = "󰌪";
        };
      };

      pulseaudio = {
        format = "{icon} {volume}%";
        on-click = "pavucontrol";
        format-muted = "󰝟";
        format-icons = {
          headphone = "󰋋";
          headset = "󰋎";
          default = [
            "󰕿"
            "󰖀"
            "󰕾"
          ];
        };
      };

      battery = {
        format = "{icon} {capacity}%";
        states.critical = 20;
        format-icons = {
          charging = "󱐋";
          default = [
            "󰁻"
            "󰁽"
            "󰁿"
            "󰂁"
            "󰁹"
          ];
        };
      };

      network = {
        format-wifi = "󰖩";
        format-ethernet = "󰈀";
        format-linked = "󱎔";
        format-disconnected = "󰀦";
        on-click = "foot --app-id impala impala";
      };

      idle_inhibitor = {
        format = "{icon}";
        format-icons = {
          activated = "󰅶";
          deactivated = "󰛊";
        };
      };

      bluetooth = {
        format = "󰂯";
        format-off = "󰂲";
        format-connected = "󰂰";
        on-click = "foot --app-id bluetui bluetui";
      };
    };

    style = lib.mkAfter ''
      * {
          font-family: "${config.stylix.fonts.monospace.name}", "Symbols Nerd Font Mono";
          border-radius: ${toString config.customSettings.theme.borderRadius}px;
      }

      window#waybar {
          background-color: ${config.stylix.targets.waybar.background};
      }

      ${builtins.readFile ./style.css}
    '';
  };
}
