{
  den.aspects.shell-tools = {
    homeManager = { pkgs, ... }: {
      programs.yazi = {
        enable = true;
        shellWrapperName = "y";
        settings = {
          mgr = {
            show_hidden = false;
            sort_by = "natural";
            sort_sensitive = false;
          };
        };
      };

      home.packages = with pkgs; [
        ffmpegthumbnailer
        unar
        poppler-utils
        exiftool
        fd
        imagemagick
      ];
    };
  };
}
