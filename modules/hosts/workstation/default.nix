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
        browser.extra = [ "google-chrome" ];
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

      # Work chat/mail at login via XDG autostart (packages come from den.aspects.work).
      provides.soumya.homeManager =
        { config, pkgs, ... }:
        let
          apps = "${config.home.profileDirectory}/share/applications";
          # -a with Tuta's runAsTrayApp setting starts it hidden in the tray.
          tutaHidden = pkgs.makeDesktopItem {
            name = "tutanota-desktop";
            desktopName = "Tuta";
            exec = "tutanota-desktop -a";
          };
        in
        {
          xdg.autostart = {
            enable = true;
            entries = [
              "${tutaHidden}/share/applications/tutanota-desktop.desktop"
              "${apps}/com.github.dagmoller.whatsapp-electron.desktop"
            ];
          };

          # Electron registers its tray icon once at launch; DMS (Type=notify) reports
          # ready only after its StatusNotifierWatcher is up.
          xdg.configFile."systemd/user/app-@autostart.service.d/after-dms.conf".text = ''
            [Unit]
            After=dms.service
          '';
        };
    };
  };
}
