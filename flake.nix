{
  description = "User environments for macOS and Debian";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    nix-darwin = {
      url = "github:LnL7/nix-darwin/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    home-manager = {
      url = "github:nix-community/home-manager/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    {
      nixpkgs,
      nix-darwin,
      home-manager,
      ...
    }:
    let
      darwinUsername = "jesse";
      # Absolute path to the cloned repo — used for out-of-store symlinks so
      # files like the mise config can be edited without running `just rebuild`.
      # Update this if you clone to a different location.
      mkDotfilesDir = homeDirectory: "${homeDirectory}/dotfiles";

      mkHmConfig =
        { homeDirectory, hostHome }:
        {
          home-manager.useGlobalPkgs = true;
          home-manager.useUserPackages = true;
          home-manager.backupFileExtension = "bak";
          home-manager.extraSpecialArgs = {
            dotfilesDir = mkDotfilesDir homeDirectory;
          };
          home-manager.users.${darwinUsername} =
            { lib, ... }:
            {
              imports = [ hostHome ];
              home.username = lib.mkForce darwinUsername;
              home.homeDirectory = lib.mkForce homeDirectory;
            };
        };

      # Standalone Home Manager for Debian and other non-NixOS hosts.
      mkStandaloneHome =
        {
          system,
          username,
          homeDirectory,
          hostHome,
        }:
        home-manager.lib.homeManagerConfiguration {
          pkgs = import nixpkgs { inherit system; };
          extraSpecialArgs = {
            dotfilesDir = mkDotfilesDir homeDirectory;
          };
          modules = [
            hostHome
            {
              home.username = username;
              home.homeDirectory = homeDirectory;
              home.backupFileExtension = "bak";
            }
          ];
        };
    in
    {
      darwinConfigurations."jmbp" = nix-darwin.lib.darwinSystem {
        system = "aarch64-darwin";
        specialArgs = {
          username = darwinUsername;
          dotfilesDir = mkDotfilesDir "/Users/${darwinUsername}";
        };
        modules = [
          ./hosts/jmbp
          home-manager.darwinModules.home-manager
          (mkHmConfig {
            homeDirectory = "/Users/${darwinUsername}";
            hostHome = ./hosts/jmbp/home.nix;
          })
        ];
      };

      homeConfigurations.finn = mkStandaloneHome {
        system = "x86_64-linux";
        username = "case";
        homeDirectory = "/home/case";
        hostHome = ./hosts/finn/home.nix;
      };
    };
}
