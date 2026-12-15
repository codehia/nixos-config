{ lib, ... }: {
  den.aspects.boot = {
    settings.plymouthTheme = lib.mkOption {
      type = lib.types.str;
      default = "connect";
      description = "Boot splash: a theme name from adi1090x-plymouth-themes.";
    };

    nixos =
      { host, pkgs, ... }:
      let
        theme = host.settings.boot.plymouthTheme;
      in
      {
        console = {
          font = "ter-v24n";
          packages = [ pkgs.terminus_font ];
          earlySetup = true;
        };
        boot = {
          loader = {
            systemd-boot = {
              enable = true;
              consoleMode = "0";
            };
            efi.canTouchEfiVariables = true;
          };
          plymouth = {
            enable = true;
            inherit theme;
            themePackages = [
              (pkgs.adi1090x-plymouth-themes.override { selected_themes = [ theme ]; })
            ];
          };
          kernelParams = [
            "quiet"
            "splash"
            "boot.shell_on_fail"
            "udev.log_level=3"
            "rd.udev.log_level=3"
            "rd.systemd.show_status=false"
            "amd_pstate=active"
          ];
          consoleLogLevel = 0;
        };
      };
  };
}
