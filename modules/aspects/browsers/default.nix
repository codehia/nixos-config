{ den, lib, ... }:
let
  zen = import ./_zen.nix;
  helium = import ./_helium.nix;
in
{
  flake-file.inputs = {
    zen-browser = zen.flakeInput;
    helium = helium.flakeInput;
  };

  den.aspects.browser = {
    settings = {
      default = lib.mkOption {
        type = lib.types.enum [
          "zen"
          "helium"
        ];
        default = "helium";
        description = "Default browser (mimeApps, $BROWSER, WM launch bind); see _<name>.nix.";
      };
      extra = lib.mkOption {
        type = lib.types.listOf lib.types.str;
        default = [ "google-chrome" ];
        description = "Extra nixpkgs browser attrs installed for users on this host.";
      };
    };

    includes = [ (den.batteries.unfree [ "google-chrome" ]) ];

    homeManager =
      {
        host,
        pkgs,
        inputs',
        ...
      }:
      let
        # settings.browser.default picks the mimeApps, $BROWSER and the
        # `default-browser` launcher the WM binds call.
        browser = { inherit zen helium; }.${host.settings.browser.default};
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
            (zen.package inputs')
            (helium.package inputs')
            (pkgs.writeShellScriptBin "default-browser" ''exec ${browser.command} "$@"'')
          ]
          ++ map (name: pkgs.${name}) host.settings.browser.extra;
        };
      };
  };
}
