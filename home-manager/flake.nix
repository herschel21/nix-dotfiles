{
  description = "Home Manager configuration of harshelm";

  inputs = {
    # Specify the source of Home Manager and Nixpkgs.
    nixpkgs.url = "github:nixos/nixpkgs/nixpkgs-unstable";
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Only for kernel builds (nixos-26.11). Fixed commit, so updates never change the compiler.
    nixpkgs-kernel.url = "github:NixOS/nixpkgs/c0e0185d28c3e3e945c9a937dc59cc1f7ea5c684";
  };

  outputs =
    {
      nixpkgs,
      home-manager,
      nixpkgs-kernel,
      ...
    }:
    let
      system = "x86_64-linux";
      pkgs = nixpkgs.legacyPackages.${system};
    in
    {
      homeConfigurations."harshelm" = home-manager.lib.homeManagerConfiguration {
        inherit pkgs;

        # Specify your home configuration modules here, for example,
        # the path to your home.nix.
        modules = [ ./home.nix ];

        # Optionally use extraSpecialArgs
        # to pass through arguments to home.nix
      };

      # Used by bootstrap.sh, so a fresh install gets the version in flake.lock
      packages.${system}.home-manager = home-manager.packages.${system}.home-manager;

      devShells.${system}.kernel = import ./shells/kernel.nix {
        pkgs = nixpkgs-kernel.legacyPackages.${system};
      };
    };
}
