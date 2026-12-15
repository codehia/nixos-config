{
  flake-file.inputs.zen-browser = {
    url = "github:0xc000022070/zen-browser-flake";
    inputs.nixpkgs.follows = "nixpkgs-unstable";
  };

  den.aspects.browser.zen = {
    browsers = {
      name = "zen";
      command = "zen-beta";
      desktop = "zen-beta.desktop";
    };
    homeManager =
      { inputs', ... }:
      {
        home.packages = [ inputs'.zen-browser.packages.beta ];
      };
  };
}
