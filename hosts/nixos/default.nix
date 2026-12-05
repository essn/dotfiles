{ ... }:
{
  imports = [
    ../../modules/nixos
    # Add hardware-configuration.nix after running `nixos-generate-config`:
    #   ./hardware-configuration.nix
  ];

  networking.hostName = "nixos";
}
