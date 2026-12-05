{ lib, dotfilesDir, ... }:
{
  # Profiles for the Homebrew-installed nono cask.
  home-manager.sharedModules = [
    (import ./mk-live-config.nix { inherit lib dotfilesDir; } {
      dir = "nono";
      target = "nono/profiles";
    })
  ];
}
