{
  den.aspects.base-packages = {
    nixos =
      { pkgs, ... }:
      {
        environment.systemPackages = with pkgs; [
          vim
          wget
        ];
      };

    provides.to-users.homeManager =
      { pkgs, ... }:
      {
        home.packages = with pkgs; [
          cowsay
          fortune
        ];
        # vim stays as a terminal fallback; hide its launcher entries.
        xdg.desktopEntries = {
          gvim = {
            name = "GVim";
            noDisplay = true;
          };
          vim = {
            name = "Vim";
            noDisplay = true;
          };
        };
      };
  };
}
