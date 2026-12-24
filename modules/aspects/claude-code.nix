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
          # plugins = { inherit (inputs) caveman ponytail mattpocock-skills; };
          enable = true;
          package = inputs'.claude-code.packages.default;
        };
        # Workaround for home-manager#9906 (fixed on master by #10299): link the
        # plugins directly instead of using `programs.claude-code.plugins`.
        xdg.configFile = {
          "claude/skills/caveman".source = inputs.caveman;
          "claude/skills/ponytail".source = inputs.ponytail;
          "claude/skills/mattpocock-skills".source = inputs.mattpocock-skills;
        };
        # Matches a comment that came with the fix in home-manager's module.
        warnings = lib.optional (lib.hasInfix "linked as a whole" (builtins.readFile "${inputs.home-manager}/modules/programs/claude-code/lib.nix")) "home-manager#9906 is fixed: go back to programs.claude-code.plugins";
        home.packages = [
          inputs'.claude-desktop.packages.claude-desktop
          pkgs.nodejs # plugin hooks (caveman) shell out to `node`
        ];
      };
  };
}
