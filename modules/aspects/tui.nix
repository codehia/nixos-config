{
  den.aspects.tui = {
    homeManager = { pkgs, ... }: {
      programs.btop.enable = true;
      home.packages = with pkgs; [
        htop
        iotop
        iftop
        ncdu
        fastfetch
        pulsemixer
        bluetui
        strace
        ltrace
        lsof
        sysstat
        lm_sensors
        ethtool
        pciutils
        usbutils
      ];
    };
  };
}
