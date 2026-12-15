# Thinkpad host — aspect definition + host declaration.
# Hardware and disko configs live in ./_nixos, imported by den's import-tree battery (schema.nix).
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

        nixos =
          { ... }:
          {
            networking.networkmanager.wifi.powersave = false;

            # Built-in keyboard: Caps Lock (scancode 3a) sends Esc. Kernel-level, so it
            # applies in every compositor, the greeter and the TTY; external keyboards unchanged.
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
