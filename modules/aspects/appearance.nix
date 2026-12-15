# Appearance aspect: stylix (fonts, cursor, base16 theming). Colors come from rose-pine.nix.
# catppuccin/nix is kept, switched off, in catppuccin.nix.
{
  inputs,
  lib,
  ...
}:
{
  flake-file.inputs = {
    stylix = {
      url = "github:nix-community/stylix/release-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  den.aspects.appearance = {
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
      { pkgs, inputs', ... }:
      let
        apple = inputs'.apple-fonts.packages;
      in
      {
        imports = [ inputs.stylix.homeModules.stylix ];

        stylix = {
          enable = true;
          autoEnable = true;
          # HM-side overlays are ignored under home-manager.useGlobalPkgs (and warn).
          overlays.enable = false;
          polarity = "dark";

          cursor = {
            package = pkgs.phinger-cursors;
            name = "phinger-cursors-light";
            size = 32;
          };

          fonts = {
            sansSerif = {
              package = apple.sf-pro;
              name = "SF Pro";
            };
            serif = {
              package = pkgs.noto-fonts;
              name = "Noto Serif";
            };
            monospace = {
              package = apple.sf-mono;
              name = "SF Mono";
            };
            emoji = {
              package = pkgs.noto-fonts-color-emoji;
              name = "Noto Color Emoji";
            };
          };

          targets = {
            dank-material-shell.enable = false;
            hyprland.enable = false;
            hyprlock.enable = false;
            kitty.fonts.enable = false; # Iosevka font set directly in kitty config
            ghostty.fonts.enable = false; # JetBrainsMono set directly in ghostty config
            # Qt uses a ready-made Kvantum theme instead (rose-pine.nix)
            qt.enable = false;
            gtk.flatpakSupport.enable = false; # no flatpak apps; avoids ~/.themes
            zen-browser.profileNames = [ "Default Profile" ];
          };
        };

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
        # cursor already lives in ~/.local/share/icons (on XCURSOR_PATH); skip ~/.icons
        home.pointerCursor.dotIcons.enable = false;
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
