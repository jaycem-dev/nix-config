{
  description = "Main flake configuration for NixOS";

  inputs = {
    nixpkgs.url = "https://channels.nixos.org/nixos-unstable/nixexprs.tar.zst";
    aurora.url = "github:aurora-silicon/nixos-aurora/channel-testing";
    nix-flatpak.url = "github:gmodena/nix-flatpak/?ref=latest";
    stylix.url = "github:nix-community/stylix";
    # TODO: swap to nixpkgs once it ships Hex >= 3.5.0, the first release
    # with the Asahi Vulkan fix (rune#1052).
    hex.url = "github:anomalyco/hex/v3.6.1";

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

      homeModules = home: [
        home-manager.nixosModules.home-manager
        {
          home-manager = {
            useGlobalPkgs = true;
            useUserPackages = true;
            backupFileExtension = "backup";
            extraSpecialArgs = commonArgs;
            users.${user} = home;
          };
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
          modules = [ ./hosts/desktop ] ++ homeModules ./hosts/desktop/home.nix;
        };
        asahi = aurora.inputs.nixpkgs.lib.nixosSystem {
          system = systems.linux-arm;
          specialArgs = commonArgs;
          modules = [ ./hosts/asahi ] ++ homeModules ./hosts/asahi/home.nix;
        };
      };
    };
}
