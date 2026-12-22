# Appearance aspect: brings together stylix, rose-pine, catppuccin (kept, switched off)
# and fonts, plus the GTK, Qt and dark-mode settings they share.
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
      # Set Qt theme vars at the system level so all sessions (greetd-started
      # compositors, D-Bus activated apps, xdg-open chains) inherit them.
      environment.sessionVariables = {
        QT_AUTO_SCREEN_SCALE_FACTOR = "0";
        QT_QPA_PLATFORMTHEME = "kvantum";
        QT_STYLE_OVERRIDE = "kvantum";
      };
    };

    homeManager =
      { pkgs, ... }:
      {
        # GTK: adw-gtk3 without -dark follows gsettings color-scheme natively,
        # so the DMS dark mode toggle propagates correctly to Nautilus etc.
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
        # Default to dark; DMS toggle writes to this key at runtime.
        dconf.settings."org/gnome/desktop/interface".color-scheme = "prefer-dark";
        # Qt: Kvantum platform theme; the theme files come from rose-pine.nix.
        qt = {
          enable = true;
          platformTheme.name = "kvantum";
          style.name = "kvantum";
        };
        # Kvantum Manager ships with the Kvantum style package; the theme is set by nix, so hide it.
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
