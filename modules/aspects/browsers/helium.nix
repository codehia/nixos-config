{
  flake-file.inputs.helium = {
    url = "github:AlvaroParker/helium-nix";
    inputs.nixpkgs.follows = "nixpkgs-unstable";
  };

  den.aspects.browser.helium = {
    browsers = {
      name = "helium";
      command = "helium";
      desktop = "helium.desktop";
    };
    homeManager =
      { inputs', ... }:
      {
        home.packages = [ inputs'.helium.packages.default ];
      };
  };
}
