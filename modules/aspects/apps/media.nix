{ den, ... }: {
  den.aspects.media = {
    includes = [
      (den.batteries.unfree [
        "stremio-linux-shell"
      ])
    ];
    homeManager = { pkgs, ... }: {
      home.packages = with pkgs; [
        kdePackages.gwenview
        vlc
        stremio-linux-shell
      ];
    };
  };
}
