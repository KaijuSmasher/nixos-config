{
  description = "KaijuSmasher's Flake.";

  inputs = {
    nixpkgs.url = "nixpkgs/nixos-unstable";
    home-manager.url = "github:nix-community/home-manager/master";
    home-manager.inputs.nixpkgs.follows = "nixpkgs";
  };

  outputs = {
    self,
    nixpkgs,
    home-manager,
    ...
  }: let
    lib = nixpkgs.lib;
    system = "x86_64-linux";
    pkgs = import nixpkgs {
      inherit system;
      config.allowUnfree = true;
    };
  in {
    nixosConfigurations = {
      # Laptop
      rhiannon = lib.nixosSystem {
        inherit system;
        modules = [./hosts/rhiannon];
      };
      # Desktop PC (hostname "Artoria")
      artoria = lib.nixosSystem {
        inherit system;
        modules = [./hosts/artoria];
      };
    };
    homeConfigurations = {
      kaijusmasher = home-manager.lib.homeManagerConfiguration {
        inherit pkgs;
        modules = [./home.nix];
      };
    };
  };
}
