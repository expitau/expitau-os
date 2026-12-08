{
  description = "System Configuration";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    { self, nixpkgs, ... }@inputs:
    {
      legacyPackages.x86_64-linux = self.nixosConfigurations.formic.pkgs;
      lib = nixpkgs.lib;

      nixosConfigurations = {
        formic = nixpkgs.lib.nixosSystem {
          system = "x86_64-linux";
          specialArgs = { inherit inputs; };
          modules = [
            inputs.home-manager.nixosModules.default
            ./configurations/formic/configuration.nix

            # Hacks
            {
              nixpkgs.overlays = [
                (final: prev: {
                  discord =
                    (import (builtins.getFlake "github:NixOS/nixpkgs/f4a03c008967841f2a0b3cb7c436fc6fc31671f6").outPath
                      {
                        system = "x86_64-linux";
                        config.allowUnfree = true;
                      }
                    ).discord;

                  r2modman =
                    (import (builtins.getFlake "github:NixOS/nixpkgs/f4a03c008967841f2a0b3cb7c436fc6fc31671f6").outPath
                      {
                        system = "x86_64-linux";
                        config.allowUnfree = true;
                      }
                    ).r2modman;

                  dconf2nix = final.haskellPackages.callCabal2nix "dconf2nix" (builtins.fetchTree {
                    type = "github";
                    owner = "gvolpe";
                    repo = "dconf2nix";
                    rev = "dd1dacf17ed97be48d459e6c72524872fd0e6ab6";
                  }) { };
                })
              ];

              # Make `nixpkgs#...` on this machine resolve to this flake
              nixpkgs.flake.setFlakeRegistry = false;
              nixpkgs.flake.setNixPath = false;
              nix.registry.nixpkgs.flake = inputs.self;
              nix.nixPath = [ "nixpkgs=${inputs.nixpkgs}" ];
            }
          ];
        };
        acetic = nixpkgs.lib.nixosSystem {
          system = "x86_64-linux";
          specialArgs = { inherit inputs; };
          modules = [
            inputs.home-manager.nixosModules.default
            ./configurations/acetic/configuration.nix
          ];
        };
        peracetic = nixpkgs.lib.nixosSystem {
          system = "x86_64-linux";
          specialArgs = { inherit inputs; };
          modules = [
            inputs.home-manager.nixosModules.default
            ./configurations/acetic/configuration.nix
            ({ lib, ... }: {
              networking.hostName = lib.mkForce "peracetic";
            })
          ];
        };
      };
    };
}
