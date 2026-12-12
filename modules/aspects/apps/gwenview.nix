# Image viewer — gwenview, the default for images.
{ lib, ... }:
{
  den.aspects.desktop-apps.homeManager =
    { pkgs, ... }:
    {
      home.packages = [ pkgs.kdePackages.gwenview ];
      xdg.mimeApps.defaultApplications = lib.genAttrs [
        "image/jpeg"
        "image/png"
        "image/gif"
        "image/webp"
        "image/x-webp"
        "image/svg+xml"
        "image/bmp"
        "image/tiff"
        "image/avif"
        "image/heif"
      ] (_: "org.kde.gwenview.desktop");
    };
}
