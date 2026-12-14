# Thinkpad host — aspect definition + host declaration.
# Hardware and disko configs are _-prefixed (excluded from import-tree) and imported explicitly.
{ den, ... }:
{
  den = {
    hosts.x86_64-linux.thinkpad = {
      settings = {
        greetd = {
          user = "deus";
          session = "uwsm start hyprland-uwsm.desktop";
        };
        # Laptop display: a regular-aspect greeter wallpaper.
        dms.greeterWallpaper = "regular/surendra-rajawat-natures-beauty.png";
      };
      users = {
        deus = { };
        soumya = { };
      };
    };

    aspects = {
      # deus on this host only (den host-qualified aspect).
      "deus@thinkpad".includes = [ den.aspects.gaming ];
      "soumya@thinkpad".includes = [ den.aspects.claude-code ];

      thinkpad = {
        excludes = [ den.aspects.greetd.autologin ];

        nixos =
          { ... }:
          {
            imports = [
              ./_hardware-configuration.nix
              ./_disko-config.nix
            ];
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
