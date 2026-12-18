{ aurora, config, ... }:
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
in
{
  imports = [
    aurora.nixosModules.hardware
    ./hardware-configuration.nix
    ./fex-rootfs.nix
    ../../nixos
    (aurora + "/modules/steam.nix")
    ({ config, ... }@args: import (aurora + "/modules/sep.nix") (args // { pkgs = auroraPkgs; }))
    (
      { config, utils, ... }@args:
      import (aurora + "/modules/fex-mesa.nix") (args // { pkgs = auroraPkgs; })
    )

    # The installed module expects the full Apple Silicon module's boot options.
    (
      { config, ... }@args:
      import aurora.nixosModules.installed (
        args
        // {
          pkgs = auroraPkgs;
          config = config // {
            boot = config.boot // {
              m1n1CustomLogo = null;
              m1n1ExtraOptions = "";
            };
            hardware.asahi.pkgs = auroraPkgs;
          };
        }
      )
    )
  ];

  services.fprintd.package = auroraPkgs.fprintd;
  aurora.sep.requirePasswordAfterBoot = false;

  # The upgrade's silent self-check invokes aurora-speaker-tuning via PATH.
  systemd.services.aurora-speaker-upgrade.path = [ auroraPkgs.speakerguardd-v2 ];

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

  customSettings.theme = {
    name = "vesper";
    # opacity = 0.95;
    # borderRadius = 10;
  };

  environment.systemPackages = [ auroraPkgs.fex ];

  # Flutter's ARM64 engine looks here instead of using Fontconfig:
  # https://github.com/NixOS/nixpkgs/issues/573374
  fonts.fontDir.enable = true;
  systemd.tmpfiles.rules = [
    "d /usr/share 0755 root root - -"
    "L /usr/share/fonts - - - - /run/current-system/sw/share/X11/fonts"
  ];

  # workaround for some toolkings like rune not using gpu
  environment.sessionVariables = {
    VK_DRIVER_FILES = "${config.hardware.graphics.package}/share/vulkan/icd.d/asahi_icd.aarch64.json";
    WGPU_ADAPTER_NAME = "Apple M1";
  };

  programs.steam = {
    enable = true;
    package = auroraPkgs.steam.override { proton = null; };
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
      # Aurora hides GRUB by default; show the menu
      # timeout = 1;
      timeoutStyle = "menu";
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
