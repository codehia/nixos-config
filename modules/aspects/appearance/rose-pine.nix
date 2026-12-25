{ inputs, ... }:
{
  flake-file.inputs.rose-pine.url = "github:codehia/rose-pine-nix";

  den.aspects.rose-pine.homeManager = { pkgs, ... }: {
    imports = [ inputs.rose-pine.homeModules.default ];
    rose-pine.enable = true;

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
      qt.enable = false;
    };

    programs.delta.options.syntax-theme = "rose-pine";

    qt.kvantum = {
      enable = true;
      settings.General.theme = "rose-pine-iris";
      # Temporary, until rose-pine-nix adds a Qt module.
      themes = [
        (pkgs.runCommand "rose-pine-kvantum-flat" { } ''
          mkdir -p $out/share
          cp -r ${pkgs.rose-pine-kvantum}/share/Kvantum/themes $out/share/Kvantum
        '')
      ];
    };
  };
}
