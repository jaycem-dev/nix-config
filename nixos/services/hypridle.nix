{
  config,
  lib,
  pkgs,
  ...
}:
let
  hyprctl = lib.getExe' config.programs.hyprland.package "hyprctl";
  hyprlock = lib.getExe config.programs.hyprlock.package;
  brightnessctl = lib.getExe pkgs.brightnessctl;
  pidof = lib.getExe' pkgs.procps "pidof";
  monitorOn = "${hyprctl} dispatch 'hl.dsp.dpms({ action = [[enable]] })'";
  monitorOff = "${hyprctl} dispatch 'hl.dsp.dpms({ action = [[disable]] })'";
  lock = "${hyprctl} dispatch 'hl.dsp.exec_cmd([[${pidof} hyprlock >/dev/null || ${hyprlock}]])'";
in
{
  programs.hyprlock.enable = true;

  environment.etc."xdg/hypr/hypridle.conf".text = ''
    general {
      lock_cmd = ${lock}
      before_sleep_cmd = ${lock}
      after_sleep_cmd = ${monitorOn}
      inhibit_sleep = 3
    }

    listener {
      timeout = 120
      on-timeout = ${monitorOff}
      on-resume = ${monitorOn}
    }

    listener {
      timeout = 120
      on-timeout = ${brightnessctl} -sd kbd_backlight set 0
      on-resume = ${brightnessctl} -rd kbd_backlight
    }

    listener {
      timeout = 180
      on-timeout = ${lock}
    }
  '';

  # Supply a lock screen even if the user has no Hyprlock config.
  environment.etc."xdg/hypr/hyprlock.conf".source =
    "${config.programs.hyprlock.package}/share/hypr/hyprlock.conf";

  systemd.user.services.hypridle.restartTriggers = [
    config.environment.etc."xdg/hypr/hypridle.conf".source
  ];
}
