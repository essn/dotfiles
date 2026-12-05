{
  config,
  lib,
  dotfilesDir,
  pkgs,
  ...
}:
{
  home.packages = [ pkgs.neovim ];

  # Out-of-store symlink so edits to nvim/ take effect immediately without rebuilding.
  # Uses home.activation rather than xdg.configFile because home-manager recurses into
  # directory sources and fails its $HOME boundary check on the individual files found.
  # Plain home.packages (not programs.neovim) is used so home-manager doesn't manage
  # ~/.config/nvim itself and clobber the symlink on each rebuild.
  home.activation.nvimConfig = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    nvim_config="${config.xdg.configHome}/nvim"
    nvim_source="${dotfilesDir}/modules/home/programs/nvim"
    if [ ! -L "$nvim_config" ] || [ "$(readlink "$nvim_config")" != "$nvim_source" ]; then
      if [ -e "$nvim_config" ] && [ ! -L "$nvim_config" ]; then
        # A real directory/file: keep it rather than deleting user data
        $DRY_RUN_CMD mv "$nvim_config" "$nvim_config.bak.$(date +%s)"
      else
        $DRY_RUN_CMD rm -f "$nvim_config"
      fi
      $DRY_RUN_CMD ln -sfn "$nvim_source" "$nvim_config"
    fi
  '';
}
