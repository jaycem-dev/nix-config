{ aurora, pkgs, ... }:
{
  imports = [
    aurora.inputs.apple-silicon.nixosModules.default
    aurora.nixosModules.default
    aurora.nixosModules.installed
    ./hardware-configuration.nix
    ./fex-rootfs.nix
    ../../nixos
  ];

  nixpkgs.overlays = [
    aurora.inputs.apple-silicon.overlays.default
    aurora.overlays.default
  ];

  aurora.desktop = "minimal"; # dont's install DE
  aurora.sep.requirePasswordAfterBoot = false;

  # speakerguardd v2 (the aurora default) fails its silent speaker self-check on
  # this J313: the right amp's VSENSE/ISENSE map does not match the device tree,
  # which leaves the speakers at the kernel's floor (silent). Use the older
  # speakersafetyd daemon until v2 supports this board.
  aurora.speakers.stack = "speakersafetyd";

  boot.initrd.luks.devices."cryptroot" = {
    allowDiscards = true;
    bypassWorkqueues = true;
  };
  zramSwap.enable = true;
  networking.hostName = "asahi";
  system.stateVersion = "25.05";

  services.logind.settings.Login = {
    HandleLidSwitch = "poweroff";
    HandleLidSwitchExternalPower = "poweroff";
    HandleLidSwitchDocked = "poweroff";
  };

  environment.systemPackages = [ pkgs.fex ];

  # Flutter's ARM64 engine looks here instead of using Fontconfig:
  # https://github.com/NixOS/nixpkgs/issues/573374
  fonts.fontDir.enable = true;
  systemd.tmpfiles.rules = [
    "d /usr/share 0755 root root - -"
    "L /usr/share/fonts - - - - /run/current-system/sw/share/X11/fonts"
  ];

  # workaround for some toolkings like rune not using gpu
  environment.sessionVariables = {
    VK_DRIVER_FILES = "${pkgs.mesa}/share/vulkan/icd.d/asahi_icd.aarch64.json";
    WGPU_ADAPTER_NAME = "Apple M1";
  };

  programs.steam = {
    enable = true;
    package = pkgs.steam.override { proton = null; };
  };

  boot.loader = {
    systemd-boot.enable = false;
    efi.canTouchEfiVariables = false;

    # The macOS ESP is only ~476 MiB. GRUB has to copy each generation's
    # kernel + initrd there (root is LUKS, so it can't read /nix/store).
    # Keep just the current and one previous generation.
    grub = {
      configurationLimit = 2;
      # Aurora hides GRUB by default; show the menu
      # timeout = 1;
      timeoutStyle = "menu";
    };
  };

  hardware = {
    # asahi.enable = true;
    bluetooth.enable = true;
  };

  swapDevices = [
    {
      device = "/var/lib/swapfile";
      size = 8 * 1024;
    }
  ];

}
