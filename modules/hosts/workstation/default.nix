# Workstation host — aspect definition + host declaration.
# Hardware and disko configs live in ./_nixos, imported by den's import-tree battery (schema.nix).
{ den, ... }:
{
  den = {
    hosts.x86_64-linux.workstation = {
      settings = {
        boot.plymouthTheme = "hexagon_dots";
        greetd = {
          user = "soumya";
        };
        browser.default = "zen";
      };
      users = {
        soumya = { };
      };
    };

    aspects.workstation = {
      includes = [
        den.aspects.desktop-host
        den.aspects.rtsx-card-reader
      ];
    };
  };
}
