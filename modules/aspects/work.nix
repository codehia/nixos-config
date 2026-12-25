{ den, ... }: {
  den.aspects.work = {
    includes = [
      den.aspects.zoom
      (den.batteries.unfree [ "slack" ])
    ];
    homeManager =
      {
        config,
        pkgs,
        lib,
        ...
      }:
      let
        inherit (pkgs.unstable) appimageTools;
        tuta = pkgs.unstable.tutanota-desktop.override {
          appimageTools = lib.mergeAttrs appimageTools {
            wrapType2 =
              args:
              appimageTools.wrapType2 (
                lib.mergeAttrs args {
                  extraPkgs =
                    fhsPkgs: with fhsPkgs; [
                      libsecret
                      libnotify
                    ];
                }
              );
          };
        };
        apps = "${config.home.profileDirectory}/share/applications";
        # -a with Tuta's runAsTrayApp setting starts it hidden in the tray.
        tutaHidden = pkgs.makeDesktopItem {
          name = "tutanota-desktop";
          desktopName = "Tuta";
          exec = "tutanota-desktop -a";
        };
        # -i: start in the tray.
        remminaTray = pkgs.makeDesktopItem {
          name = "remmina-tray";
          desktopName = "Remmina";
          exec = "remmina -i";
        };
      in
      {
        home.packages = with pkgs; [
          slack
          whatsapp-electron
          tuta
        ];

        # Work apps at login via XDG autostart (Remmina itself: dev-tools).
        xdg.autostart = {
          enable = true;
          entries = [
            "${tutaHidden}/share/applications/tutanota-desktop.desktop"
            "${apps}/com.github.dagmoller.whatsapp-electron.desktop"
            "${remminaTray}/share/applications/remmina-tray.desktop"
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
}
