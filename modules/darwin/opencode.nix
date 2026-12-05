{ lib, dotfilesDir, ... }:
{
  # Config for the Homebrew-installed opencode cask.
  home-manager.sharedModules = [
    (import ./mk-live-config.nix { inherit lib dotfilesDir; } {
      dir = "opencode";
      target = "opencode";
    })
  ];
}
