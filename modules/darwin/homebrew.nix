{ ... }:
{
  homebrew = {
    enable = true;
    onActivation = {
      autoUpdate = true;
      cleanup = "uninstall";
      extraFlags = [ "--force" ];
    };

    taps = [ "docker/tap" ];

    brews = [
      # Build essentials — kept in Homebrew so Mise can find them when
      # compiling language runtimes (Python, Ruby, etc.) from source
      "gcc"
      "openssl"
      "zlib"
      "bzip2"
      "readline"
      "sqlite"
      "ncurses"
      "xz"
      "tcl-tk"
      "libxml2"
      "libffi"
      "cmake"
      "qemu"
      "e2fsprogs"
      "php"
      "leiningen"
      "coreutils"
      "amass"
      "subfinder"
      "llvm" # Faustlive, but keeping
      "go-parquet-tools"
      "jupyterlab"
      "hf"
      "herdr"
      "mole"
      "nono"
      "ripgrep" # opencode dependency
      "opencode"
      "checksec"
      "z3" # openshell dependency
      "openshell"
      "teleport"
    ];

    casks = [
      "yap-app"
      "claude-code"
      "ghostty"
      "cmux"
      "zed"
      "supercollider"
      "blackhole-16ch"
      "docker/tap/sbx"
      "font-hack-nerd-font"
    ];
  };
}
