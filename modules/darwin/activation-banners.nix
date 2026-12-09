# Prints section headers during `darwin-rebuild switch` so the Nix system,
# Homebrew, and home-manager phases are easy to tell apart in the output.
# nix-darwin runs activation in a fixed order: system steps -> homebrew ->
# postActivation (where home-manager hooks in). mkBefore puts each banner at
# the top of its phase.
{ lib, config, ... }:
let
  banner = color: title: ''
    printf >&2 '\n\e[1;%sm━━━━━━━━━━ %s ━━━━━━━━━━\e[0m\n' '${color}' '${title}'
  '';
in
{
  system.activationScripts = {
    preActivation.text = lib.mkBefore (banner "34" "Nix (system)");
    homebrew.text = lib.mkIf config.homebrew.enable (lib.mkBefore (banner "33" "Homebrew"));
    postActivation.text = lib.mkBefore (banner "35" "Home Manager");
  };
}
