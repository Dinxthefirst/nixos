{
  description = "NixOS config flake";

  outputs = inputs @ {
    self,
    nixpkgs,
    home-manager,
    ...
  }: let
    user = "toft";
    system = "x86_64-linux";
    stateVersion = "26.05";
    pkgs = nixpkgs.legacyPackages.${system};

    mkConfig = hostname: hostSystem:
      nixpkgs.lib.nixosSystem {
        specialArgs = {
          inherit inputs hostname user;
          system = hostSystem;
        };
        modules = [
          (inputs.import-tree ./modules)
          ./hosts/${hostname}/hardware-configuration.nix
          ./hosts/${hostname}/user.nix
          home-manager.nixosModules.home-manager
          {
            system.stateVersion = stateVersion;

            home-manager = {
              useGlobalPkgs = true;
              useUserPackages = true;
              extraSpecialArgs = {inherit inputs;};
              users.${user}.home = {
                inherit stateVersion;
                username = user;
                homeDirectory = "/home/${user}";
              };
              backupFileExtension = "backup";
            };

            users.users.${user} = {
              isNormalUser = true;
              extraGroups = ["networkmanager" "wheel"];
            };
          }
        ];
      };
  in {
    nixosConfigurations = {
      laptop = mkConfig "laptop" "x86_64-linux";
      desktop = mkConfig "desktop" "x86_64-linux";
      pi = mkConfig "pi" "aarch64-linux";
    };
  };

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    zen-browser = {
      url = "github:0xc000022070/zen-browser-flake";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        home-manager.follows = "home-manager";
      };
    };
    hyprland = {
      url = "github:hyprwm/Hyprland";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    creamlinux = {
      url = "github:Novattz/creamlinux-installer/17ad517a459f1a41a40bef2642ee952859147ab5";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nix-flatpak.url = "github:gmodena/nix-flatpak";
    import-tree.url = "github:vic/import-tree";
  };

  nixConfig = {
    substituters = [
      "https://cache.nixos.org"
      "https://hyprland.cachix.org"
      "https://ghostty.cachix.org"
    ];
    trusted-substituters = [
      "https://hyprland.cachix.org"
      "https://ghostty.cachix.org"
    ];
    trusted-public-keys = [
      "cache.nixos.org-1:6NCHdD59X431o0gWypbMrAURkbJ16ZPMQFGspcDShjY="
      "hyprland.cachix.org-1:a7pgxzMz7+chwVL3/pzj6jIBMioiJM7ypFP8PwtkuGc="
      "ghostty.cachix.org-1:QB389yTa6gTyneehvqG58y0WnHjQOqgnA+wBnpWWxns="
    ];
  };
}
