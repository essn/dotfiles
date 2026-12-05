{ pkgs, lib, ... }:
{
  programs.ssh = {
    enable = true;
    enableDefaultConfig = false;

    # OrbStack and PVE includes are macOS-only
    includes = lib.optionals pkgs.stdenv.hostPlatform.isDarwin [
      "~/.orbstack/ssh/config"
      "~/.ssh/config.d/pve"
      "~/.ssh/config.d/rc-pve"
      "~/.ssh/config.d/straylight"
      # Docker sandboxes (path contains a space, so it must be quoted)
      "\"~/Library/Application Support/com.docker.sandboxes/sandboxes/ssh/config\""
    ];

    # Use Bitwarden as the SSH agent for all connections (macOS only)
    settings = lib.optionalAttrs pkgs.stdenv.hostPlatform.isDarwin {
      "*" = {
        IdentityAgent = "~/Library/Containers/com.bitwarden.desktop/Data/.bitwarden-ssh-agent.sock";
        # known_hosts can't be `Include`d; list it alongside the default file
        UserKnownHostsFile = "~/.ssh/known_hosts \"~/Library/Application Support/com.docker.sandboxes/sandboxes/ssh/known_hosts\"";
      };
      # xterm-ghostty terminfo isn't present on remote hosts; degrade gracefully
      # "orb *.orb".SetEnv = "TERM=xterm-256color";
      "orb *.orb".SetEnv = {
        TERM = "xterm-256color";
      };
    };
  };
}
