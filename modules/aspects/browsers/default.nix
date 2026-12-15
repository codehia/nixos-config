{ den, lib, ... }:
{
  den.quirks.browsers.description = "Installed browsers the default can be picked from";

  den.aspects.browser = {
    settings = {
      default = lib.mkOption {
        type = lib.types.enum [
          "zen"
          "helium"
        ];
        default = "helium";
        description = "Default browser (mimeApps, $BROWSER, WM launch bind); see <name>.nix.";
      };
      extra = lib.mkOption {
        type = lib.types.listOf lib.types.str;
        default = [ "google-chrome" ];
        description = "Extra nixpkgs browser attrs installed for users on this host.";
      };
    };

    includes = [
      den.aspects.browser.zen
      den.aspects.browser.helium
      (den.batteries.unfree [ "google-chrome" ])
    ];

    keybinds = [
      {
        mods = "super";
        key = "w";
        cmd = "default-browser";
        desc = "Browser";
      }
    ];

    homeManager =
      {
        host,
        pkgs,
        browsers,
        ...
      }:
      let
        # settings.browser.default picks the mimeApps, $BROWSER and the
        # `default-browser` launcher the WM binds call.
        browser = lib.findFirst (
          entry: entry.name == host.settings.browser.default
        ) (throw "settings.browser.default: no such browser") browsers;
      in
      {
        xdg.mimeApps = {
          enable = true;
          defaultApplications = lib.genAttrs [
            "text/html"
            "x-scheme-handler/http"
            "x-scheme-handler/https"
            "x-scheme-handler/about"
            "x-scheme-handler/unknown"
          ] (_: browser.desktop);
        };
        home = {
          sessionVariables.BROWSER = browser.command;
          packages = [
            (pkgs.writeShellScriptBin "default-browser" ''exec ${browser.command} "$@"'')
          ]
          ++ map (name: pkgs.${name}) host.settings.browser.extra;
        };
      };
  };
}
