{
  description = "Homelab NixOS Flake Configuration";

  inputs = {
    # NixOS (26.11). Note: system.stateVersion in configuration.nix stays "25.11" on purpose.
    nixpkgs.url = "github:nixos/nixpkgs/nixos-26.11";

    arion.url = "github:hercules-ci/arion";
    arion.inputs.nixpkgs.follows = "nixpkgs";

    sops-nix.url = "github:Mic92/sops-nix";
    sops-nix.inputs.nixpkgs.follows = "nixpkgs";
  };

  outputs = { self, nixpkgs, arion, sops-nix, ... }@inputs: {
    nixosConfigurations = {
      yoga-homelab = nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";
        
        specialArgs = { 
          inherit inputs; 
          homelabDomain = "naufarrel.dev";
        };

        modules = [
          arion.nixosModules.arion
          sops-nix.nixosModules.sops
          ./yoga/configuration.nix
        ];
      };
    };
  };
}
