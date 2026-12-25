{ den, ... }:
{
  den = {
    hosts.x86_64-linux.thinkpad = {
      settings = {
        boot.plymouthTheme = "red_loader";
        greetd = {
          user = "deus";
        };
      };
      users = {
        deus = { };
        soumya = { };
      };
    };

    aspects = {
      thinkpad = {
        excludes = [ den.aspects.greetd.autologin ];

        nixos = {
          networking.networkmanager.wifi.powersave = false;

          # Turn Caps Lock into Esc on the built-in keyboard.
          services.udev.extraHwdb = ''
            evdev:atkbd:dmi:*
             KEYBOARD_KEY_3a=esc
          '';
        };

        includes = [
          den.aspects.desktop-host
          den.aspects.rtsx-card-reader
          den.aspects.mullvad
          den.aspects.ios-devices
          den.aspects.laptop
          den.aspects.bluetooth
        ];
      };
    };
  };
}
