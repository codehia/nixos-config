{ den, ... }:
{
  den.aspects.laptop = {
    nixos = { pkgs, ... }: {
      environment.systemPackages = [ pkgs.brightnessctl ];
      # Fixes brightness keys not working until DMS restarts.
      services.udev.packages = [ pkgs.brightnessctl ];
    };

    includes = [
      den.aspects.tlp
      den.aspects.upower
      den.aspects.libinput
      den.aspects.dms.laptop
    ];
  };
}
