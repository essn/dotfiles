{ ... }:
{
  imports = [
    ../../modules/nixos
  ];

  networking.hostName = "finn";

  # Placeholders so the flake evaluates; the finn rebuild task replaces these
  # with a disko layout, static networking, OpenSSH on 2223, fail2ban,
  # Tailscale and sops-nix.
  fileSystems."/" = {
    device = "/dev/disk/by-label/nixos";
    fsType = "ext4";
  };
  boot.loader.grub.devices = [ "/dev/sda" ];
}
