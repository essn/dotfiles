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
      username = "jesse";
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
          home-manager.users.${username} =
            { lib, ... }:
            {
              imports = [ hostHome ];
              home.username = lib.mkForce username;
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
            }
          ];
        };
    in
    {
      darwinConfigurations."jmbp" = nix-darwin.lib.darwinSystem {
        system = "aarch64-darwin";
        specialArgs = {
          inherit username;
          dotfilesDir = mkDotfilesDir "/Users/${username}";
        };
        modules = [
          ./hosts/jmbp
          home-manager.darwinModules.home-manager
          (mkHmConfig {
            homeDirectory = "/Users/${username}";
            hostHome = ./hosts/jmbp/home.nix;
          })
        ];
      };

      homeConfigurations.finn = mkStandaloneHome {
        system = "x86_64-linux";
        username = "jesse";
        homeDirectory = "/home/jesse";
        hostHome = ./hosts/finn/home.nix;
      };
    };
}
