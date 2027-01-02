{
  aurora,
  config,
  lib,
  ...
}:
let
  # Keep Aurora's patched packages private to the modules that need them.
  auroraPkgs = import aurora.inputs.nixpkgs {
    system = "aarch64-linux";
    overlays = [
      aurora.inputs.apple-silicon.overlays.default
      aurora.overlays.default
    ];
    config.allowUnfree = true;
    config.problems.handlers."gtk+".broken = "warn";
  };

  withAuroraPkgs =
    path:
    {
      config,
      lib,
      utils,
      ...
    }:
    import path {
      inherit config lib utils;
      pkgs = auroraPkgs;
    };

  # Stage 2 expects settings normally provided by the full Apple Silicon module.
  installed =
    { config, lib, ... }:
    import aurora.nixosModules.installed {
      inherit lib;
      pkgs = auroraPkgs;

      config = lib.recursiveUpdate config {
        boot.m1n1CustomLogo = null;
        boot.m1n1ExtraOptions = "";
        hardware.asahi.pkgs = auroraPkgs;
      };
    };
in
{
  imports = [
    aurora.nixosModules.hardware
    ./hardware-configuration.nix
    ./fex-rootfs.nix
    ../../nixos
    (aurora + "/modules/steam.nix")
    (withAuroraPkgs (aurora + "/modules/sep.nix"))
    (withAuroraPkgs (aurora + "/modules/fex-mesa.nix"))
    (
      { config, lib, ... }:
      import (aurora + "/modules/flatpak.nix") {
        inherit lib;
        pkgs = auroraPkgs;
        # This host already configures its own desktop portals.
        config = lib.recursiveUpdate config { aurora.desktop = null; };
      }
    )
    installed
  ];

  services.fprintd.package = auroraPkgs.fprintd;
  aurora.sep.requirePasswordAfterBoot = false;

  boot.initrd.luks.devices."cryptroot" = {
    allowDiscards = true;
    bypassWorkqueues = true;
  };
  zramSwap.enable = true;
  networking.hostName = "asahi";
  system.stateVersion = "25.05";

  # Concurrent compiler jobs exhausted RAM and swap on this 8 GiB host.
  nix.settings = {
    max-jobs = 1;
    cores = 2;
  };

  environment.systemPackages = [ auroraPkgs.fex ];

  # TODO: Retest nixpkgs Heroic once our pin includes the ARM64 store helper lookup fix.
  # https://nixpk.gs/pr-tracker.html?pr=593389
  services.flatpak.packages = [ "com.heroicgameslauncher.hgl" ];

  environment.etc."xdg/hypr/hypridle.conf".text = lib.mkAfter ''
    listener {
      timeout = 300
      on-timeout = ${lib.getExe' config.systemd.package "systemctl"} suspend
    }
  '';

  # Flutter's ARM64 engine looks here instead of using Fontconfig:
  # https://github.com/NixOS/nixpkgs/issues/573374
  fonts.fontDir.enable = true;
  systemd.tmpfiles.rules = [
    "d /usr/share 0755 root root - -"
    "L /usr/share/fonts - - - - /run/current-system/sw/share/X11/fonts"
  ];

  programs.steam = {
    enable = true;
    package = auroraPkgs.steam.override {
      extraEnv.STEAM_FORCE_DESKTOPUI_SCALING = "2.0";
    };
  };

  boot.loader = {
    systemd-boot.enable = false;
    efi.canTouchEfiVariables = false;

    # The macOS ESP is only ~476 MiB. GRUB has to copy each generation's
    # kernel + initrd there (root is LUKS, so it can't read /nix/store).
    # Keep just the current and one previous generation.
    grub = {
      enable = true;
      efiSupport = true;
      efiInstallAsRemovable = true;
      device = "nodev";
      configurationLimit = 2;
    };
  };

  hardware = {
    bluetooth.enable = true;
  };

  swapDevices = [
    {
      device = "/var/lib/swapfile";
      size = 8 * 1024;
    }
  ];

}
