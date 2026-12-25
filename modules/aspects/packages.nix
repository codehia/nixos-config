{
  den.aspects.base-packages = {
    nixos = { pkgs, ... }: {
      environment.systemPackages = with pkgs; [
        vim
        wget
      ];
    };

    homeManager = { pkgs, ... }: {
      home.packages = with pkgs; [
        cowsay
        fortune
      ];
      # Hide vim from the app launcher.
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
