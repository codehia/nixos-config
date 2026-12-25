{
  den.aspects.vcs = {
    homeManager.programs.lazygit = {
      enable = true;
      settings = {
        disableStartupPopups = true;
        confirmOnQuit = false;
        notARepository = "skip";
        git.diffRenderers = [
          {
            colorArg = "always";
            command = ''delta --paging=never --features="mellow-barbet" --syntax-theme="rose-pine"'';
          }
        ];
        gui = {
          nerdFontsVersion = "3";
          showRootItemInFileTree = false;
        };
      };
    };
  };
}
