{ inputs, ... }:
let
  enable = false;

  catppuccinSources =
    pkgs:
    (import inputs.catppuccin { inherit pkgs; }).packages.overrideScope (
      _: _: { whiskers = pkgs.catppuccin-whiskers; }
    );
in
{
  flake-file.inputs.catppuccin = {
    url = "github:catppuccin/nix/release-26.11";
    inputs.nixpkgs.follows = "nixpkgs";
  };

  den.aspects.catppuccin = {
    nixos = { pkgs, ... }: {
      imports = [ inputs.catppuccin.nixosModules.catppuccin ];
      catppuccin = {
        sources = catppuccinSources pkgs;
        inherit enable;
        autoEnable = true;
        flavor = "mocha";
        tty.enable = true;
        plymouth.enable = false;
      };
    };

    homeManager = { pkgs, ... }: {
      imports = [ inputs.catppuccin.homeModules.catppuccin ];
      catppuccin = {
        flavor = "mocha";
        inherit enable;
        autoEnable = true;
        sources = catppuccinSources pkgs;
        nvim.enable = false;
        kvantum.enable = true;
        cursors.enable = false;
        ghostty.enable = true;
        lazygit.enable = false;
        kitty.enable = false;
        delta.enable = false;
        tmux.enable = false;
        hyprland.enable = false;
        fish.enable = true;
        sioyek.enable = false;
      };
    };
  };
}
