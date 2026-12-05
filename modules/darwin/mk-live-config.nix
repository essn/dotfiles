# Helper (not a module): builds a home-manager module that symlinks every
# entry of ./<dir> into ~/.config/<target>/ as an out-of-store link, so edits
# take effect immediately without `just rebuild`.
{ lib, dotfilesDir }:
{ dir, target }:
{ config, ... }:
let
  src = ./. + "/${dir}";
in
{
  xdg.configFile = lib.mapAttrs' (name: _: {
    name = "${target}/${name}";
    value.source = config.lib.file.mkOutOfStoreSymlink "${dotfilesDir}/modules/darwin/${dir}/${name}";
  }) (lib.optionalAttrs (builtins.pathExists src) (builtins.readDir src));
}
