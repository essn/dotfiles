# dotfiles

Nix flake that configures my machines. Every host gets the same user environment (shell, packages, programs) from home-manager; macOS and NixOS hosts also get system-level config.

| Host | Kind | Applies with |
|---|---|---|
| `jmbp` | macOS laptop (nix-darwin + home-manager) | `just rebuild` |
| `nixos` | NixOS machine | `just rebuild` |
| `orbstack` | NixOS container in OrbStack | `just rebuild` |
| `jumpbox` | Any Linux with Nix installed (home-manager only) | `just rebuild-jumpbox` |

On Linux, `just rebuild` picks the NixOS config whose name matches the machine's hostname.

## Who installs what

- **Nix** (`modules/home/packages.nix`): CLI tools and almost everything else.
- **Homebrew** (`modules/darwin/homebrew.nix`, macOS only): GUI apps, plus the build libraries mise needs to compile runtimes.
- **Mise** (`modules/home/programs/mise/config.toml`): language runtimes and LSPs. Nix installs mise and links this config, but `just rebuild` does **not** install the tools. Run `mise install` for that.

Some files are symlinked straight from this repo, so edits apply without a rebuild: the mise config, `~/.claude/CLAUDE.md`, and `.npmrc`/`.bunfig.toml`. These links only work if the repo is cloned to `~/dotfiles`.

## Layout

```
flake.nix        # defines the hosts above
hosts/<host>/    # per-host settings (default.nix = system, home.nix = user)
modules/home/    # shared user environment (all hosts)
modules/darwin/  # macOS system config
modules/nixos/   # NixOS system config
modules/claude/  # ~/.claude/CLAUDE.md
justfile         # all the commands below
```

## Fresh setup

Do these steps on every host first:

1. Clone the repo to `~/dotfiles`. The path matters.
2. Create `~/.config/git/local` with your identity. It is not tracked, and git includes it:
   ```
   [user]
       name  = Your Name
       email = you@example.com
       signingkey = ssh-ed25519 AAAA...
   ```

### macOS (`jmbp`)

```bash
# 1. Install Nix and Homebrew
curl --proto '=https' --tlsv1.2 -sSf -L https://install.determinate.systems/nix | sh -s -- install
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"

# 2. First switch. darwin-rebuild doesn't exist yet, so run it from the flake
cd ~/dotfiles
sudo nix run nix-darwin -- switch --flake .#jmbp

# 3. Install Verdaccio, the local npm registry, from upstream (open a new shell so just/mise are on PATH)
just bootstrap-verdaccio

# 4. Install runtimes
mise install
```

Step 3 is needed because npm/bun point at Verdaccio on `127.0.0.1:4873`, which a launchd agent starts at login. Verdaccio is itself installed by mise, so the first install has to bypass it. Logs are in `~/Library/Logs/verdaccio.log`.

### NixOS (`nixos`)

```bash
cd ~/dotfiles
nixos-generate-config --show-hardware-config > hosts/nixos/hardware-configuration.nix
# uncomment ./hardware-configuration.nix in hosts/nixos/default.nix, then commit both
sudo nixos-rebuild switch --flake .#nixos
```

### OrbStack (`orbstack`)

It doesn't need a hardware config because it uses the LXC container module. `hosts/orbstack/default.nix` hardcodes `networking.hostName = "orbstack"`, so change it if your machine has a different name.

```bash
cd ~/dotfiles
sudo nixos-rebuild switch --flake .#orbstack
```

### Non-NixOS Linux (`jumpbox`)

This host only gets the home-manager user environment. The flake sets the username to `jumpbox`.

```bash
cd ~/dotfiles
# just isn't installed yet, so run what `just rebuild-jumpbox` runs
NIX_CONFIG="experimental-features = nix-command flakes" nix run home-manager/master -- switch --flake .#jumpbox
```

## Daily use

| Command | What it does |
|---|---|
| `just rebuild` | Apply config (`just rebuild-jumpbox` on the jumpbox) |
| `just diff` | Build and show what would change (not on jumpbox) |
| `just check` | Validate the flake |
| `just update [input...]` | Update all flake inputs, or only the ones named |
| `just gc` | Delete old generations, optimise the store, prune mise |
| `just fmt` | Format all Nix files (`just install-hooks` formats staged ones on commit) |

`just --list` also shows the Nix store check/repair recipes.

## Adding a host

1. Copy the closest `hosts/<host>/` directory to `hosts/<new-name>/`.
2. Add an entry to `flake.nix` next to the matching existing host: `darwinConfigurations`, `nixosConfigurations`, or `homeConfigurations` via `mkStandaloneHome`.
3. Bootstrap it the same way as the host you copied.
