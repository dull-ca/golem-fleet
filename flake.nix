{
  description = "Declare a fleet of machines and render what golemctl, pulumi and provisioning consume";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";

    pyproject-nix = {
      url = "github:pyproject-nix/pyproject.nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    uv2nix = {
      url = "github:pyproject-nix/uv2nix";
      inputs.pyproject-nix.follows = "pyproject-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    pyproject-build-systems = {
      url = "github:pyproject-nix/build-system-pkgs";
      inputs.pyproject-nix.follows = "pyproject-nix";
      inputs.uv2nix.follows = "uv2nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    dull-nix.url = "github:dull-ca/nix";
  };

  outputs =
    {
      nixpkgs,
      pyproject-nix,
      pyproject-build-systems,
      uv2nix,
      dull-nix,
      ...
    }:
    let
      inherit (nixpkgs) lib;

      systems = [
        "x86_64-linux"
        "aarch64-linux"
        "x86_64-darwin"
        "aarch64-darwin"
      ];

      forAllSystems = lib.genAttrs systems;

      workspace = uv2nix.lib.workspace.loadWorkspace { workspaceRoot = ./.; };

      overlay = workspace.mkPyprojectOverlay { sourcePreference = "wheel"; };

      releasePkgsFor =
        system:
        import nixpkgs {
          inherit system;
          overlays = [ dull-nix.overlays.default ];
        };

      pythonSetFor =
        pkgs:
        (pkgs.callPackage pyproject-nix.build.packages { python = pkgs.python314; }).overrideScope
          (
            lib.composeManyExtensions [
              pyproject-build-systems.overlays.default
              overlay
            ]
          );
    in
    {
      packages = forAllSystems (
        system:
        let
          pkgs = nixpkgs.legacyPackages.${system};
          releasePkgs = releasePkgsFor system;
          pythonSet = pythonSetFor pkgs;
        in
        rec {
          golem-fleet = pythonSet.mkVirtualEnv "golem-fleet-env" workspace.deps.default;
          default = golem-fleet;
          release = releasePkgs.mkReleaseCommand {
            repositoryUrl = "https://github.com/dull-ca/golem-fleet";
            hooks = ./ci/release-hooks.sh;
            releaseWorkflow = "release.yml";
          };
          release-guards = releasePkgs.releaseGuards;
        }
      );

      checks = forAllSystems (system: {
        release-guards-hold = (releasePkgsFor system).releaseGuardsTest;
      });
    };
}
