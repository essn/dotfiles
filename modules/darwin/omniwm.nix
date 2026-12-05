{
  lib,
  pkgs,
  dotfilesDir,
  ...
}:
{
  environment.systemPackages = [ pkgs.omniwm ];

  # OmniWM live-reloads settings.toml, so link its config out-of-store.
  home-manager.sharedModules = [
    (import ./mk-live-config.nix { inherit lib dotfilesDir; } {
      dir = "omniwm";
      target = "omniwm";
    })
  ];
}
