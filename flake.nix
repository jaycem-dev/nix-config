{
  description = "Main flake configuration for NixOS";

  inputs = {
    nixpkgs.url = "https://channels.nixos.org/nixos-unstable/nixexprs.tar.zst";
    aurora.url = "github:aurora-silicon/nixos-aurora/channel-testing";
    nix-flatpak.url = "github:gmodena/nix-flatpak/?ref=latest";
  };

  nixConfig = {
    extra-substituters = [
      "https://nix-community.cachix.org"
      "https://aurorasilicon.org/nixos-aurora/cache"
    ];
    extra-trusted-public-keys = [
      "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
      "aurora-nixos-1:ZxmPNEWsrzgXai+W+dlTE8cachb1xaatfXKK8X8go14="
    ];
  };

  outputs =
    {
      nixpkgs,
      aurora,
      ...
    }@inputs:
    let
      user = "jay";
      commonArgs = { inherit inputs user aurora; };

      desktopModules = [
        {
          programs.sway.enable = true;
          programs.mango.enable = true;
        }
      ];

      systems = {
        linux-arm = "aarch64-linux";
        linux = "x86_64-linux";
      };
    in
    {
      nixosConfigurations = {
        desktop = nixpkgs.lib.nixosSystem {
          system = systems.linux;
          specialArgs = commonArgs;
          modules = [ ./hosts/desktop ] ++ desktopModules;
        };
        asahi = nixpkgs.lib.nixosSystem {
          system = systems.linux-arm;
          specialArgs = commonArgs;
          modules = [ ./hosts/asahi ] ++ desktopModules;
        };
      };
    };
}
