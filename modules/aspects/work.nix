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
        tutaHidden = pkgs.makeDesktopItem {
          name = "tutanota-desktop";
          desktopName = "Tuta";
          exec = "tutanota-desktop -a";
        };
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

        xdg.autostart = {
          enable = true;
          entries = [
            "${tutaHidden}/share/applications/tutanota-desktop.desktop"
            "${apps}/com.github.dagmoller.whatsapp-electron.desktop"
            "${remminaTray}/share/applications/remmina-tray.desktop"
          ];
        };

        # Wait for DMS, so tray icons show.
        xdg.configFile."systemd/user/app-@autostart.service.d/after-dms.conf".text = ''
          [Unit]
          After=dms.service
        '';
      };
  };
}
