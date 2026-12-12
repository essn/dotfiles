# dotfiles

Nix flake for macOS (nix-darwin) and standalone Home Manager on Debian. Read `README.md` for hosts, layout, bootstrap, and `just` commands.

## Key conventions

**Homebrew vs Nix split:**
- `modules/darwin/homebrew.nix` — build essentials (gcc, openssl, readline, etc.) that Mise needs at `/opt/homebrew/opt/` when compiling runtimes; GUI casks
- `modules/home/packages.nix` — everything else, installed via Nix into the user profile
- Never duplicate a package across both

**Module organisation:**
- Programs with shell integration (zoxide, fzf, atuin, etc.) live in `modules/home/programs/default.nix` with both `enableZshIntegration` and `enableFishIntegration` set
- zsh is the host shell, fish is the Zellij shell
- Raw config files (helix/languages.toml, zellij/config.kdl, etc.) live alongside their `.nix` module file and are placed via `xdg.configFile`

**Known quirks:**
- `nix.enable = false` is required — Determinate Systems manages the Nix installation, not nix-darwin
- `system.primaryUser = "jesse"` is required for user-scoped `system.defaults` and Homebrew options
- `home.homeDirectory` is set with `lib.mkForce` in `flake.nix` to override a null value injected by home-manager's `nixos/common.nix`
- `dotfilesDir` in `flake.nix` must match the actual clone path for out-of-store symlinks to work

## Validation

Run `just check` before `just rebuild`.

## Sandbox

Work within the sandbox. If sandbox restrictions block validation, give the user the exact command to run outside the sandbox and ask them to share the result. Continue work that does not depend on that result.
