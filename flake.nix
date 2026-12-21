{
  description = "KaijuSmasher's Flake.";

  inputs = {
    nixpkgs.url = "nixpkgs/nixos-unstable";
    home-manager.url = "github:nix-community/home-manager/master";
    home-manager.inputs.nixpkgs.follows = "nixpkgs";

    # Zen Browser (not in nixpkgs), uses our nixpkgs and home-manager
    zen-browser.url = "github:0xc000022070/zen-browser-flake";
    zen-browser.inputs.nixpkgs.follows = "nixpkgs";
    zen-browser.inputs.home-manager.follows = "home-manager";
  };

  outputs = inputs @ {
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
        specialArgs = {inherit inputs;}; # makes "inputs" available in every module
        modules = [./hosts/rhiannon];
      };
      # Desktop PC (hostname "Artoria")
      artoria = lib.nixosSystem {
        inherit system;
        specialArgs = {inherit inputs;}; # makes "inputs" available in every module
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
