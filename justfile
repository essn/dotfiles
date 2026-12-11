# Apply config
[macos]
rebuild:
    sudo darwin-rebuild switch --flake .#jmbp

# Apply config (picks the nixosConfiguration matching this hostname)
[linux]
rebuild:
    sudo nixos-rebuild switch --flake .

# Apply the standalone home-manager config; also works for the first run
rebuild-jumpbox:
    NIX_CONFIG="experimental-features = nix-command flakes" nix run home-manager/master -- switch --flake .#jumpbox

# Build and show what would change
[macos]
diff:
    darwin-rebuild build --flake .#jmbp
    nix store diff-closures /run/current-system ./result

[linux]
diff:
    nixos-rebuild build --flake .
    nix store diff-closures /run/current-system ./result

check:
    nix flake check

# Update all flake inputs, or just the ones named
update *inputs:
    nix flake update {{inputs}}

gc:
    nix-collect-garbage -d
    nix store optimise
    mise prune

# Install Verdaccio from upstream (it can't install itself from the local registry)
bootstrap-verdaccio:
    NPM_CONFIG_REGISTRY=https://registry.npmjs.org BUN_CONFIG_REGISTRY=https://registry.npmjs.org mise install npm:verdaccio

fmt:
    nixfmt $(git ls-files '*.nix')

# Run git-hooks/pre-commit (nixfmt) on every commit
install-hooks:
    git config core.hooksPath git-hooks

# Scan the whole Nix store for corruption (re-hashes file contents — can be slow)
nix-check:
    nix-store --verify --check-contents

# Verify and repair any corrupted, substitutable store paths
[confirm("This will sudo-repair the Nix store. Continue?")]
nix-repair:
    sudo nix-store --verify --check-contents --repair

# Repair a single store path by re-realising it: `just nix-repair-path /nix/store/...`
nix-repair-path path:
    sudo nix-store --realise --repair {{path}}

# macOS: First Aid on the dedicated Nix Store APFS volume
[macos]
nix-disk-check:
    diskutil verifyVolume "Nix Store"
