{ lib, pkgs, ... }:
let
  hyprctl = lib.getExe' pkgs.hyprland "hyprctl";
  hyprlock = lib.getExe pkgs.hyprlock;

  monitorOn = "${hyprctl} dispatch 'hl.dsp.dpms({ action = [[enable]] })'";
  monitorOff = "${hyprctl} dispatch 'hl.dsp.dpms({ action = [[disable]] })'";
  lockCmd = "${hyprctl} dispatch 'hl.dsp.exec_cmd([[pidof hyprlock >/dev/null || ${hyprlock}]])'";
in
{
  services.hypridle = {
    enable = true;

    settings = {
      general = {
        lock_cmd = lockCmd;
        before_sleep_cmd = lockCmd;
        after_sleep_cmd = monitorOn;
        inhibit_sleep = 3;
      };

      listener = [
        {
          timeout = 120;
          on-timeout = monitorOff;
          on-resume = monitorOn;
        }
        {
          timeout = 120;
          on-timeout = "brightnessctl -sd kbd_backlight set 0";
          on-resume = "brightnessctl -rd kbd_backlight";
        }
        {
          timeout = 180;
          on-timeout = lockCmd;
        }
      ];
    };
  };
}
