{ den, ... }:
{
  flake-file.inputs = {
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
