{ den, lib, ... }:
let
  openWith = app: types: lib.genAttrs types (_: app);
in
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
        package = pkgs.unstable.sioyek;
        config = {
          should_load_tutorial_when_no_other_file = "0";
          wheel_zoom_on_cursor = "1";
        };
        bindings.fit_epub_to_window = "<C-e>";
      };

      xdg.mimeApps.defaultApplications = lib.mergeAttrsList [
        { "application/pdf" = "sioyek.desktop"; }
        (openWith "okularApplication_md.desktop" [
          "text/markdown"
          "text/x-markdown"
        ])
        (openWith "writer.desktop" [
          "text/plain"
          "text/rtf"
          "application/rtf"
          "application/msword"
          "application/vnd.ms-word"
          "application/vnd.ms-word.document.macroEnabled.12"
          "application/vnd.openxmlformats-officedocument.wordprocessingml.document"
          "application/vnd.openxmlformats-officedocument.wordprocessingml.template"
          "application/vnd.oasis.opendocument.text"
        ])
        (openWith "calc.desktop" [
          "application/vnd.ms-excel"
          "application/vnd.ms-excel.sheet.macroEnabled.12"
          "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet"
          "application/vnd.openxmlformats-officedocument.spreadsheetml.template"
          "application/vnd.oasis.opendocument.spreadsheet"
          "text/csv"
        ])
        (openWith "impress.desktop" [
          "application/mspowerpoint"
          "application/vnd.ms-powerpoint"
          "application/vnd.ms-powerpoint.presentation.macroEnabled.12"
          "application/vnd.openxmlformats-officedocument.presentationml.presentation"
          "application/vnd.openxmlformats-officedocument.presentationml.slideshow"
          "application/vnd.oasis.opendocument.presentation"
        ])
      ];
    };
  };
}
