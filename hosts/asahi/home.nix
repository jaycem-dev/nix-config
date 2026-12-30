{ lib, pkgs, ... }:
{
  imports = [ ../../home ];

  customSettings.theme.name = "vesper";

  programs.waybar.settings.mainBar.backlight.device = "apple-panel-bl";

  # TODO: Retest nixpkgs Heroic once our pin includes the ARM64 store helper lookup fix.
  # https://nixpk.gs/pr-tracker.html?pr=593389
  services.flatpak.packages = [ "com.heroicgameslauncher.hgl" ];

  services.hypridle.settings.listener = [
    {
      timeout = 300;
      on-timeout = "systemctl suspend";
    }
  ];

  # ASAHI DISPLAY ISSUE WORKAROUND
  # Xwayland is scaled by the compositor at fractional scales, which blurs
  # X11 clients. Render it at native pixels and let the clients scale.
  home.packages = [ pkgs.xrdb ];

  # Xft has no scale factor, only a DPI. 96 is the 1x baseline (and this
  # screen's actual DPI), so 2x is 96 * 2. CEF treats dpi/96 as the scale.
  xresources.properties = {
    "Xft.dpi" = 96 * 2;
  };

  wayland.windowManager.hyprland.extraConfig = ''
    hl.config({
      xwayland = { force_zero_scaling = true },
    })

    hl.on("hyprland.start", function()
      hl.exec_cmd("xrdb -merge ~/.Xresources")
      hl.exec_cmd(
        [[hyprctl dispatch 'hl.dsp.dpms({ action = "disable" })'; sleep 1; hyprctl dispatch 'hl.dsp.dpms({ action = "enable" })']]
      )
    end)
  '';
}
