{ lib, pkgs, ... }:
{
  imports = [ ../../home ];

  xdg.configFile."rex/hosts.lua".source = ./rex-hosts.lua;

  userSettings = {
    theme = {
      name = "vesper";
      # opacity = 0.9;
      # borderRadius = 10;
    };
  };

  # Sleep/suspend does not work reliably on Asahi, so don't suspend
  # Lid close is handled as a regular poweroff in hosts/asahi/default.nix instead until there's a fix
  # services.hypridle.settings.listener = [
  #   {
  #     timeout = 300;
  #     on-timeout = "systemctl suspend";
  #   }
  # ];

  # asahi needs --impure to build
  home.shellAliases.ns = lib.mkForce "nh os switch --impure";

  # asahi display issue workaround
  #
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
