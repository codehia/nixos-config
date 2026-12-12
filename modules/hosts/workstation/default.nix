# Workstation host — aspect definition + host declaration.
# Hardware and disko configs are _-prefixed (excluded from import-tree) and imported explicitly.
{ den, ... }:
{
  den = {
    hosts.x86_64-linux.workstation = {
      settings = {
        greetd = {
          user = "soumya";
          # Starts the greeter's "Hyprland" entry (hyprland.nix); uwsm re-reads its args.
          session = "uwsm start hyprland-uwsm.desktop";
        };
        browser.default = "zen";
      };
      users = {
        deus = { };
        soumya = { };
      };
    };

    aspects."deus@workstation".includes = [ den.aspects.claude-code ];
    aspects."soumya@workstation".includes = [ den.aspects.claude-code ];

    aspects.workstation = {
      nixos.imports = [
        ./_hardware-configuration.nix
        ./_disko-config.nix
      ];

      includes = [
        den.aspects.desktop-host
        den.aspects.rtsx-card-reader
      ];
    };
  };
}
