{ den, lib, ... }:
{
  den.aspects.appearance = {
    includes = with den.aspects; [
      stylix
      rose-pine
      catppuccin
      fonts
    ];

    nixos = {
      environment.sessionVariables = {
        QT_AUTO_SCREEN_SCALE_FACTOR = "0";
        QT_QPA_PLATFORMTHEME = "kvantum";
        QT_STYLE_OVERRIDE = "kvantum";
      };
    };

    homeManager = { pkgs, ... }: {
      gtk = {
        theme = {
          package = lib.mkForce pkgs.adw-gtk3;
          name = lib.mkForce "adw-gtk3";
        };
        iconTheme = {
          package = pkgs.catppuccin-papirus-folders.override {
            accent = "mauve";
            flavor = "mocha";
          };
          name = "Papirus-Dark";
        };
      };
      dconf.settings."org/gnome/desktop/interface".color-scheme = "prefer-dark";
      qt = {
        enable = true;
        platformTheme.name = "kvantum";
        style.name = "kvantum";
      };
      xdg = {
        systemDirs.data = [ "${pkgs.gtk3}/share/gsettings-schemas/${pkgs.gtk3.name}" ];
        desktopEntries.kvantummanager = {
          name = "Kvantum Manager";
          noDisplay = true;
        };
      };
    };
  };
}
