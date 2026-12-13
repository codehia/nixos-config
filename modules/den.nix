# Core infrastructure — bootstraps the dendritic pattern.
#
# den:          Declarative host/user/aspect management (the "dendritic" module system).
# flake-file:   Lets individual modules declare flake inputs inline; aggregated by `nix run .#write-flake`.
# import-tree:  Auto-discovers all .nix files in modules/ (files prefixed with _ are excluded).
# flake-parts:  The underlying flake module system (mkFlake).
{ inputs, ... }:
{
  imports = with inputs; [
    flake-file.flakeModules.auto-follow
    flake-file.flakeModules.dendritic
    den.flakeModules.dendritic
  ];

  flake-file.inputs = {
    den.url = "github:denful/den";
    import-tree.url = "github:denful/import-tree";
    flake-file.url = "github:denful/flake-file";
    flake-parts.url = "github:hercules-ci/flake-parts";
    nixpkgs.url = "github:nixos/nixpkgs/nixos-26.11";
    nixpkgs-unstable.url = "github:nixos/nixpkgs?ref=nixos-unstable";
  };
  # Only building for x86_64-linux. Add more systems here for other architectures.
  # List of system architectures
  systems = [ "x86_64-linux" ];
}
