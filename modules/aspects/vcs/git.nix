{
  den.aspects.vcs = {
    homeManager = { pkgs, ... }: {
      programs = {
        delta = {
          enable = true;
          enableGitIntegration = true;
          # lazygit's diff pane uses these too (lazygit.nix diffRenderers).
          options = {
            side-by-side = true;
            line-numbers = true;
          };
        };

        git = {
          enable = true;
          includes = [ { path = "${pkgs.delta.src}/themes.gitconfig"; } ];
          settings = {
            init.defaultBranch = "main";
            merge = {
              tool = "delta";
              conflictStyle = "zdiff3";
            };
            diff = {
              tool = "delta";
              context = 3;
              colorMoved = "dimmed-zebra";
            };
          };
        };
      };
    };
  };
}
