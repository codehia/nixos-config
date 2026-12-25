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
  systems = [ "x86_64-linux" ];
}
