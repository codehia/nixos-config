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
        # Zen ignores the package's extraPrefs, and its policies cannot set these prefs.
        xdg.configFile."zen/Default Profile/user.js".text = ''
          user_pref("services.sync.engine.spaces", true);
          user_pref("zen.spaces-sync.normal-tabs", false);
        '';
      };
  };
}
