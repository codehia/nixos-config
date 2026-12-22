{
  den.aspects.shell-tools.homeManager = {
    programs.eza = {
      enable = true;
      icons = "auto";
      git = true;
      extraOptions = [ "--group-directories-first" ];
    };
    home.shellAliases.la = "eza -la";
  };
}
