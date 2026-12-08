# Desktop integration services — flatpak, appimage. Default apps live with each app
# (apps/*.nix, xdg.mimeApps).
{
  den.aspects.desktop-services = {
    nixos = {
      services.flatpak.enable = true;
      programs.appimage.enable = true;
    };
  };
}
