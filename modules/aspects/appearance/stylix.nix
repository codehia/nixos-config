# stylix: base16 colors for apps rose-pine-nix does not cover, plus the cursor.
# Fonts are set in fonts.nix; targets rose-pine-nix replaces are turned off in rose-pine.nix.
{ inputs, ... }:
let
  scheme = pkgs: "${pkgs.base16-schemes}/share/themes/rose-pine.yaml";
in
{
  flake-file.inputs.stylix = {
    url = "github:nix-community/stylix/release-26.11";
    inputs.nixpkgs.follows = "nixpkgs";
  };

  den.aspects.stylix = {
    # System half of stylix: TTY colors only.
    nixos =
      { pkgs, ... }:
      {
        imports = [ inputs.stylix.nixosModules.stylix ];
        stylix = {
          enable = true;
          autoEnable = false;
          overlays.enable = false;
          homeManagerIntegration.autoImport = false;
          base16Scheme = scheme pkgs;
          targets.console.enable = true;
        };
      };

    homeManager =
      { pkgs, ... }:
      {
        imports = [ inputs.stylix.homeModules.stylix ];

        stylix = {
          enable = true;
          autoEnable = true;
          base16Scheme = scheme pkgs;
          # HM-side overlays are ignored under home-manager.useGlobalPkgs (and warn).
          overlays.enable = false;
          polarity = "dark";

          cursor = {
            package = pkgs.phinger-cursors;
            name = "phinger-cursors-light";
            size = 32;
          };

          targets = {
            dank-material-shell.enable = false;
            hyprland.enable = false;
            hyprlock.enable = false;
            ghostty.fonts.enable = false; # JetBrainsMono set directly in ghostty config
            gtk.flatpakSupport.enable = false; # no flatpak apps; avoids ~/.themes
            zen-browser.profileNames = [ "Default Profile" ];
          };
        };

        # cursor already lives in ~/.local/share/icons (on XCURSOR_PATH); skip ~/.icons
        home.pointerCursor.dotIcons.enable = false;
      };
  };
}
