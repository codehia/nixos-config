{ den, ... }: {
  den.aspects.media = {
    includes = [
      den.aspects.music
      (den.batteries.unfree [
        "stremio-linux-shell"
      ])
    ];
    homeManager = { pkgs, ... }: {
      home.packages = with pkgs; [
        vlc
        stremio-linux-shell
      ];
    };
  };
}
