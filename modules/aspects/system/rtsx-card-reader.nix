{
  den.aspects.rtsx-card-reader = {
    nixos = { pkgs, ... }: {
      # Restart rtsx_pci when the laptop wakes from sleep, and stop it from going into power saving.
      powerManagement.resumeCommands = ''
        ${pkgs.kmod}/bin/modprobe -r rtsx_pci_sdmmc rtsx_pci
        ${pkgs.kmod}/bin/modprobe -a rtsx_pci rtsx_pci_sdmmc
      '';
      # ACTION is "bind" instead of "add", so the driver is already attached.
      services.udev.extraRules = ''
        ACTION=="bind", SUBSYSTEM=="pci", DRIVER=="rtsx_pci", ATTR{power/control}="on"
      '';
    };
  };
}
