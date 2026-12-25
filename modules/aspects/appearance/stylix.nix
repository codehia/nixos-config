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
    nixos = { pkgs, ... }: {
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

    homeManager = { pkgs, ... }: {
      imports = [ inputs.stylix.homeModules.stylix ];

      stylix = {
        enable = true;
        autoEnable = true;
        base16Scheme = scheme pkgs;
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
          ghostty.fonts.enable = false;
          gtk.flatpakSupport.enable = false;
          zen-browser.profileNames = [ "Default Profile" ];
        };
      };

      home.pointerCursor.dotIcons.enable = false;
    };
  };
}
