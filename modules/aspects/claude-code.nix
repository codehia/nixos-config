{ den, ... }:
{
  flake-file.inputs = {
    claude-code = {
      url = "github:sadjow/claude-code-nix";
      inputs.nixpkgs.follows = "nixpkgs-unstable";
    };
  };
  den.aspects.claude-code = {
    includes = [ (den.batteries.unfree [ "claude-code" ]) ];

    provides.to-users.homeManager =
      { inputs', ... }:
      {
        home.packages = [ inputs'.claude-code.packages.default ];
      };
  };
}
