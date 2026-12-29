{
  description = "NixOS and standalone Home Manager configurations";

  inputs = {
    nixpkgs.url = "https://channels.nixos.org/nixos-unstable/nixexprs.tar.zst";
    aurora.url = "github:aurora-silicon/nixos-aurora/channel-testing";
    nix-flatpak.url = "github:gmodena/nix-flatpak/?ref=latest";
    stylix.url = "github:nix-community/stylix";

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    caveman = {
      url = "github:JuliusBrussee/caveman/v2.6.0";
      flake = false;
    };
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
      home-manager,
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

      homeConfiguration =
        system: module:
        home-manager.lib.homeManagerConfiguration {
          pkgs = nixpkgs.legacyPackages.${system};
          extraSpecialArgs = commonArgs;
          modules = [ module ];
        };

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

      homeConfigurations = {
        "${user}@desktop" = homeConfiguration systems.linux ./hosts/desktop/home.nix;
        "${user}@asahi" = homeConfiguration systems.linux-arm ./hosts/asahi/home.nix;
      };
    };
}
