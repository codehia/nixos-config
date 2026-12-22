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
            # Look comes from programs.delta.options (git.nix), read via git config.
            command = ''delta --paging=never --features="mellow-barbet" --syntax-theme="rose-pine"'';
          }
        ];
        gui = {
          nerdFontsVersion = "3";
          theme.selectedLineBgColor = [ "reverse" ];
          showRootItemInFileTree = false;
        };
      };
    };
  };
}
