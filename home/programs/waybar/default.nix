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
        "hyprland/workspaces"
        "tray"
        "hyprland/submap"
      ];

      modules-center = [
        "power-profiles-daemon"
        "clock"
        "idle_inhibitor"
      ];

      modules-right = [
        "privacy"
        "network"
        "backlight"
        "bluetooth"
        "pulseaudio"
        "battery"
      ];

      "hyprland/workspaces" = {
        show-special = true;
        persistent-workspaces."*" = 5;
      };

      backlight.format = " {percent}%";

      clock = {
        format = "{:%A %d, %H:%M}";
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
          performance = "";
          balanced = "";
          power-saver = "";
        };
      };

      pulseaudio = {
        format = "{icon} {volume}%";
        on-click = "pavucontrol";
        format-muted = "";
        format-icons = {
          headphone = "";
          headset = "";
          default = [
            ""
            ""
            ""
          ];
        };
      };

      battery = {
        format = "{icon} {capacity}%";
        states.critical = 20;
        format-icons = {
          charging = "";
          default = [
            ""
            ""
            ""
            ""
            ""
          ];
        };
      };

      network = {
        format-wifi = "";
        format-ethernet = "";
        format-linked = "";
        format-disconnected = "";
        on-click = "foot --app-id impala impala";
      };

      idle_inhibitor = {
        format = "{icon}";
        format-icons = {
          default = "";
        };
      };

      bluetooth = {
        format = "";
        format-connected = " {device_battery_percentage}%";
        on-click = "foot --app-id bluetui bluetui";
        tooltip-format = "{controller_alias}\t{controller_address}\n\n{num_connections} connected";
        tooltip-format-connected = "{controller_alias}\t{controller_address}\n\n{num_connections} connected\n\n{device_enumerate}";
        tooltip-format-enumerate-connected = "{device_alias}\t{device_address}";
        tooltip-format-enumerate-connected-battery = "{device_alias}\t{device_address}\t{device_battery_percentage}%";
      };
    };

    style = lib.mkAfter ''
      * {
          font-family: "${config.stylix.fonts.monospace.name}", "Font Awesome 7 Free", "Font Awesome 7 Brands";
          border-radius: ${toString config.customSettings.theme.borderRadius}px;
      }
      ${builtins.readFile ./style.css}
    '';
  };
}
