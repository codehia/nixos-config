# catppuccin/nix (per-app Catppuccin modules), merged into the appearance aspect.
# Off: rose-pine.nix sets the colors. `enable` switches both halves; before turning it
# on, take out rose-pine.nix, which themes the same apps.
{ inputs, ... }:
let
  enable = false;

  # catppuccin/nix compiles whiskers (Rust) from source for every port; swap in the
  # cache.nixos.org build from nixpkgs (same version, 2.10.0).
  # ponytail: drop once catppuccin/nix uses nixpkgs' catppuccin-whiskers itself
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

  den.aspects.appearance = {
    nixos =
      { pkgs, ... }:
      {
        imports = [ inputs.catppuccin.nixosModules.catppuccin ];
        # Mocha VT palette (console.colors) — the Linux console approximates all
        # colors to its 16-slot palette, so this is what makes named
        # colors on the TTY render as Catppuccin hues.
        catppuccin = {
          sources = catppuccinSources pkgs;
          inherit enable;
          autoEnable = true;
          flavor = "mocha";
          tty.enable = true;
          # Boot splash comes from settings.boot.plymouthTheme (boot.nix); catppuccin would conflict
          # on boot.plymouth.theme otherwise. Only the splash theme; plymouth itself stays on.
          plymouth.enable = false;
        };
      };

    homeManager =
      { pkgs, ... }:
      {
        imports = [ inputs.catppuccin.homeModules.catppuccin ];
        catppuccin = {
          flavor = "mocha";
          inherit enable;
          autoEnable = true;
          sources = catppuccinSources pkgs;
          nvim.enable = false; # configured directly in init.lua
          kvantum.enable = true; # Qt theming via Kvantum
          cursors.enable = false; # stylix.cursor handles this
          ghostty.enable = true;
          # theme file uses old gui.authorColors; lazygit 0.66 tries to migrate it in /nix/store and exits
          lazygit.enable = false;
          kitty.enable = false; # stylix themes kitty
          delta.enable = false; # managed via git.nix
          tmux.enable = false;
          hyprland.enable = false;
          fish.enable = true; # fish syntax colors (stylix only sets the terminal palette)
          sioyek.enable = false; # stylix themes sioyek
        };
      };
  };
}
