{
  den.aspects.core-services = {
    nixos.services = {
      gvfs.enable = true;
      fwupd.enable = true;
    };
  };
}
