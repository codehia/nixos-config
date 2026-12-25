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

    homeManager =
      {
        inputs',
        lib,
        pkgs,
        ...
      }:
      {
        programs.claude-code = {
          enable = true;
          package = inputs'.claude-code.packages.default;
        };
        xdg.configFile = {
          "claude/skills/caveman".source = inputs.caveman;
          "claude/skills/ponytail".source = inputs.ponytail;
          "claude/skills/mattpocock-skills".source = inputs.mattpocock-skills;
        };
        # Warn when the home-manager fix lands.
        warnings = lib.optional (lib.hasInfix "linked as a whole" (builtins.readFile "${inputs.home-manager}/modules/programs/claude-code/lib.nix")) "home-manager#9906 is fixed: go back to programs.claude-code.plugins";
        home.packages = [
          inputs'.claude-desktop.packages.claude-desktop
          # Plugin requirements
          pkgs.nodejs
        ];
      };
  };
}
