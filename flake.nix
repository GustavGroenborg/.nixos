{
  description = "A very basic flake";

  inputs = {
    nixpkgs.url = "https://channels.nixos.org/nixos-26.11/nixexprs.tar.zst";
    nixpkgs-unstable.url = "https://channels.nixos.org/nixos-unstable/nixexprs.tar.zst";
    nixos-hardware = {
      url = "github:NixOS/nixos-hardware";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    home-manager = {
      url = "github:nix-community/home-manager/release-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Other packages
    hushmic.url = "github:Fovty/hushmic-nix";
    stregsystemet-cli = {
      url = "github:GustavGroenborg/stregsystemet-cli";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };
  
  outputs = { hushmic, nixpkgs, nixos-hardware, home-manager, ... }@inputs:
    let
      system = "x86_64-linux";
      pkgs = import inputs.nixpkgs { inherit system; };
      pkgs-unstable = import inputs.nixpkgs-unstable {
        inherit system;
        config.allowUnfree = true;
      };
    in
      {
        nixosConfigurations = {
          t480 = nixpkgs.lib.nixosSystem {
            inherit system;
            specialArgs = { inherit inputs; };
            modules = [
              ./hosts/t480/configuration.nix
              home-manager.nixosModules.home-manager
              {
                home-manager.useGlobalPkgs   = true;
                home-manager.useUserPackages = true;
                home-manager.extraSpecialArgs = { inherit pkgs-unstable; };
              }
            ];
          };
          desktop = nixpkgs.lib.nixosSystem {
            inherit system;
            modules = [
              ./hosts/desktop/configuration.nix
              home-manager.nixosModules.home-manager
              {
                home-manager.useGlobalPkgs   = true;
                home-manager.useUserPackages = true;
                home-manager.extraSpecialArgs = { inherit hushmic pkgs-unstable; };
              }
            ]
            ++ (with nixos-hardware.nixosModules; [
              common-cpu-amd
              common-cpu-amd-pstate
              common-gpu-amd
              common-pc-ssd
            ]);
          };
        };

        devShells.${system} = {
          cc-tools   = import ./shells/cc-tools.nix { inherit pkgs; };
          java-tools = import ./shells/java-tools.nix { inherit pkgs; };
          haskell    = import ./shells/haskell.nix { inherit pkgs; };
          java25     = import ./shells/java.nix {
            inherit pkgs;
            jdk = pkgs.jdk25_headless;
          };
        };
      };
}
