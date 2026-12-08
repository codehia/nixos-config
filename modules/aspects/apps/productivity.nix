{ den, ... }:
{
  den.aspects.desktop-apps = {
    includes = [
      (den.batteries.unfree [
        "bitwarden-desktop"
        "bitwarden-cli"
        "obsidian"
      ])
    ];

    homeManager = { pkgs, ... }: {
      home.packages = with pkgs; [
        libreoffice
        kdePackages.okular
        bitwarden-desktop
        bitwarden-cli
        ente-auth
        obsidian
      ];
      programs.sioyek = {
        enable = true;
        # stable 2.0.0 (2023) has no epub_* settings and no highlight comments (text_annot)
        package = pkgs.unstable.sioyek;
        config = {
          should_load_tutorial_when_no_other_file = "0";
          wheel_zoom_on_cursor = "1";
        };
        # no default key; reflows the EPUB to the window size
        bindings.fit_epub_to_window = "<C-e>";
      };
    };
  };
}
