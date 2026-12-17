{ pkgs, ... }: {
  imports = [
    ./hardware-configuration.nix
    ./filesystem.nix
    ./wakealarm.nix
    ../../nixos
  ];

  boot.kernelPackages = pkgs.linuxPackages_latest;
  boot.initrd.luks.devices."luks-46a6ba01-0240-4bc9-956e-e74a1d5faf26" = {
    allowDiscards = true;
    bypassWorkqueues = true;
  };
  zramSwap.enable = true;
  networking.hostName = "desktop";
  system.stateVersion = "25.11";

  userSettings.theme = {
    name = "vesper";
    # opacity = 0.9;
    # borderRadius = 10;
  };

  # FIXME: move this and add opt
  services.sunshine = {
    enable = true;
    openFirewall = true;
    capSysAdmin = true; # KMS/DRM capture, no portal needed
  };

  hardware = {
    amdgpu.initrd.enable = true;
    bluetooth.enable = true;
  };

  # system settings
  systemSettings = {
    homelab = true;
  };

  swapDevices = [
    {
      device = "/var/lib/swapfile";
      size = 8 * 1024;
    }
  ];
}
