{ pkgs, ... }:

{
  packages = [
    pkgs.ruff
    pkgs.ty

    pkgs.bashInteractive
    pkgs.coreutils
    pkgs.curl
    pkgs.gh
    pkgs.git
    pkgs.git-cliff
    pkgs.openssh
  ];

  languages.python = {
    enable = true;
    package = pkgs.python314;
    venv.enable = true;
    uv = {
      enable = true;
      sync.enable = true;
    };
  };

  scripts.check.exec = ''
    set -e
    cd "$DEVENV_ROOT"
    ruff format --check .
    ruff check .
    ty check
    pytest
  '';

  scripts.release.exec = ''cd "$DEVENV_ROOT" && exec nix run "$DEVENV_ROOT#release" -- "$@"'';

  enterShell = ''
    echo "golem-fleet  ·  python $(python --version | cut -d' ' -f2)  ·  uv $(uv --version | cut -d' ' -f2)"
    echo "check    : ruff format --check . · ruff check . · ty check · pytest"
    echo "release  : tag the next version from main; CI publishes it to PyPI"
  '';
}
