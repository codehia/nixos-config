{ den, inputs, ... }:
{
  flake-file.inputs = {
    caveman = {
      url = "github:JuliusBrussee/caveman";
      flake = false;
    };
    ponytail = {
      url = "github:DietrichGebert/ponytail";
      flake = false;
    };
    mattpocock-skills = {
      url = "github:mattpocock/skills";
      flake = false;
    };
    claude-code = {
      url = "github:sadjow/claude-code-nix";
      inputs.nixpkgs.follows = "nixpkgs-unstable";
    };
    claude-desktop = {
      url = "github:aaddrick/claude-desktop-debian";
      inputs.nixpkgs.follows = "nixpkgs-unstable";
    };
  };

  den.aspects.claude-code = {
    includes = [
      (den.batteries.unfree [
        "claude-code"
        "claude-desktop"
      ])
    ];

    homeManager = { inputs', pkgs, ... }: {
      programs.claude-code = {
        plugins = { inherit (inputs) caveman ponytail mattpocock-skills; };
        enable = true;
        package = inputs'.claude-code.packages.default;
      };
      home.packages = [
        inputs'.claude-desktop.packages.claude-desktop
        pkgs.nodejs # plugin hooks (caveman) shell out to `node`
      ];
    };
  };
}
