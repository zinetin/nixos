{
  description = "My NixOS Flake Config";
  inputs = {

    catppuccin.url = "github:catppuccin/nix";

    craftapps = {
      url = "github:olafkfreund/nix-craftapps";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    cosmic-manager = {
      url = "github:HeitorAugustoLN/cosmic-manager";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.home-manager.follows = "home-manager";
    };

    disko = {
      url = "github:nix-community/disko";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    dolphin-overlay = {
      url = "github:rumboon/dolphin-overlay";
    };

    iridium = {
      url = "github:zinetin/iridium";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nix4nvchad = {
      url = "github:nix-community/nix4nvchad";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nix-flatpak = {
      url = "github:gmodena/nix-flatpak/?ref=latest";
    };

    nixpkgs = {
      url = "github:nixos/nixpkgs/nixos-unstable";
    };

    nixos-wsl = {
      url = "github:nix-community/NixOS-WSL";
    };

    plasma-manager = {
      url = "github:nix-community/plasma-manager";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.home-manager.follows = "home-manager";
    }; 

    end4nix = {
      url = "github:zinetin/end4nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    spicetify-nix = {
      url = "github:Gerg-L/spicetify-nix";
    };

    wallpapers = {
      url = "github:zinetin/wallpapers";
    };
    
    zen-browser = {
      url = "github:0xc000022070/zen-browser-flake";
      inputs.nixpkgs.follows = "nixpkgs";
    };

  };
  
  outputs = {self, home-manager, nix-flatpak, nixpkgs, nixos-wsl, ...} @inputs: {

# Not WSL
    
    nixosConfigurations = {
      # Laptop that I got for very cheap that is very good
      z-hp255 = nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";
        specialArgs = { inherit inputs; };
        modules = [
          ./nixos/hosts/z-hp255/configuration.nix
          nix-flatpak.nixosModules.nix-flatpak
          home-manager.nixosModules.home-manager 
        ];
      };


      # GAMING laptop - Acer nitro an515-56
      z-nitro = nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";
        specialArgs = { inherit inputs; };
        modules = [
          ./nixos/hosts/z-nitro/configuration.nix
          nix-flatpak.nixosModules.nix-flatpak
          home-manager.nixosModules.home-manager
        ];
      };

# WSL

    # GAMING laptop - Acer nitro 5 an515-56 but its running in wsl
      z-nitro-wsl = nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";
        specialArgs = { inherit inputs; };
        modules = [
          ./nixos/hosts/z-nitro-wsl/configuration.nix
          home-manager.nixosModules.home-manager
          nixos-wsl.nixosModules.default
        ];
      };

    # Dad's pc
      z-dads-wsl = nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";
        specialArgs = { inherit inputs; };
        modules = [
          ./nixos/hosts/z-dads-wsl/configuration.nix
          home-manager.nixosModules.home-manager
          nixos-wsl.nixosModules.default
        ];
      };


# IONOS VPS
      z-ionos = nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";
        specialArgs = { inherit inputs; };
        modules = [
          ./nixos/hosts/z-ionos/configuration.nix
          inputs.disko.nixosModules.disko
          home-manager.nixosModules.home-manager
        ];
      };

# Dell optiplex from PC. 
      z-optiplex = nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";
        specialArgs = { inherit inputs; };
        modules = [
          ./nixos/hosts/z-optiplex/configuration.nix
          inputs.disko.nixosModules.disko
          home-manager.nixosModules.home-manager
        ];
      };

    };
  };
}
