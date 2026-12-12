{ lib, ... }:
{
  den.aspects.personal-apps.homeManager =
    { pkgs, ... }:
    {
      home.packages = [ pkgs.calibre ];
      # Hide unused calibre launchers. E-book viewer stays: it is the ebook MIME default.
      xdg.desktopEntries = {
        calibre-ebook-edit = {
          name = "E-book editor";
          noDisplay = true;
        };
        calibre-lrfviewer = {
          name = "LRF viewer";
          noDisplay = true;
        };
      };

      xdg.mimeApps.defaultApplications = lib.genAttrs [
        "application/epub+zip"
        "application/x-kobo-epub+zip"
        "application/x-mobipocket-ebook"
        "application/x-mobipocket-subscription"
        "application/x-mobi8-ebook"
        "application/x-sony-bbeb"
        "application/ereader"
        "application/oebps-package+xml"
        "application/x-cb7"
        "application/x-cbc"
        "application/x-cbr"
        "application/x-cbz"
        "image/vnd.djvu"
        "text/fb2+xml"
      ] (_: "calibre-ebook-viewer.desktop");
    };
}
