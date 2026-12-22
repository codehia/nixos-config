# Rosé Pine via rose-pine-nix (per-app modules).
# Apps it does not cover get the stylix scheme in stylix.nix.
# nvim has its own copy of the choice (nvim/lua/plugins/ui.lua).
{ inputs, ... }:
{
  flake-file.inputs.rose-pine.url = "github:codehia/rose-pine-nix";

  den.aspects.rose-pine.homeManager =
    { pkgs, ... }:
    {
      imports = [ inputs.rose-pine.homeModules.default ];
      rose-pine.enable = true;

      # Themed by rose-pine-nix
      stylix.targets = {
        bat.enable = false;
        btop.enable = false;
        fish.enable = false;
        fzf.enable = false;
        ghostty.enable = false;
        kitty.enable = false;
        lazygit.enable = false;
        tmux.enable = false;
        yazi.enable = false;
        # Qt uses a ready-made Kvantum theme instead (below)
        qt.enable = false;
      };

      programs.delta.options.syntax-theme = "rose-pine"; # bat theme from rose-pine-nix

      qt.kvantum = {
        enable = true;
        settings.General.theme = "rose-pine-iris";
        # The package nests its themes in Kvantum/themes, where Kvantum does not look.
        themes = [
          (pkgs.runCommand "rose-pine-kvantum-flat" { } ''
            mkdir -p $out/share
            cp -r ${pkgs.rose-pine-kvantum}/share/Kvantum/themes $out/share/Kvantum
          '')
        ];
      };
    };
}
