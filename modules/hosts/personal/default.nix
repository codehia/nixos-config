# Personal host — aspect definition + host declaration.
# Hardware and disko configs are _-prefixed (excluded from import-tree) and imported explicitly.
{ den, ... }:
{
  den = {
    hosts.x86_64-linux.personal = {
      settings = {
        greetd = {
          user = "deus";
          # Starts the greeter's "Hyprland" entry (hyprland.nix); uwsm re-reads its args.
          session = "uwsm start hyprland-uwsm.desktop";
        };
      };
      users.deus = { };
    };

    aspects = {
      # deus on this host only (den host-qualified aspect).
      "deus@personal".includes = [
        den.aspects.localsend
        den.aspects.gaming
      ];

      personal = {
        nixos =
          { config, ... }:
          {
            imports = [
              ./_hardware-configuration.nix
              ./_disko-config.nix
            ];
            boot = {
              # Memtest86+ entry in the systemd-boot menu.
              loader.systemd-boot.memtest86.enable = true;
              # Motherboard fans (Nuvoton NCT6687D-R, MSI B550), for coolercontrol: in-tree
              # nct6683 exposes PWM read-only, so it is blacklisted for the out-of-tree
              # nct6687d driver, which can write.
              extraModulePackages = [ config.boot.kernelPackages.nct6687d ];
              kernelModules = [ "nct6687" ];
              blacklistedKernelModules = [ "nct6683" ];
            };
            # sensor-log: SMART block devices (group disk).
            services.prometheus.exporters.smartctl.devices = [
              "/dev/disk/by-id/nvme-KIOXIA-EXCERIA_with_Heatsink_SSD_842F704GFA5S"
              "/dev/disk/by-id/nvme-UMIS_RPETJ256MGE2MDQ_SS0L25216X4RC21J8102"
            ];
          };

        includes = [
          den.aspects.desktop-host
          den.aspects.rtsx-card-reader
          den.aspects.mullvad
          den.aspects.coolercontrol
          den.aspects.ios-devices
          den.aspects.kanata
          den.aspects.sensor-log
        ];
      };
    };
  };
}
