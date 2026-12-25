{ den, ... }: {
  den.aspects.dev-tools = {
    includes = [ (den.batteries.unfree [ "httpie-desktop" ]) ];
    nixos.virtualisation.docker.enable = true;
    user.extraGroups = [ "docker" ];
    homeManager = { pkgs, ... }: {
      home.packages = with pkgs; [
        just
        devbox
        python3
        python3Packages.ipython
        devenv
        httpie-desktop
        beekeeper-studio
        remmina
      ];
    };
  };
}
