{
  den.aspects.desktop-services = {
    nixos = {
      services.flatpak.enable = true;
      programs.appimage.enable = true;
    };
  };
}
