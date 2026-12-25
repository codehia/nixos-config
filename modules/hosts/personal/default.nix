{ den, ... }:
{
  den = {
    hosts.x86_64-linux.personal = {
      settings = {
        greetd = {
          user = "deus";
        };
      };
      users.deus = { };
    };

    aspects = {
      personal = {
        nixos = { config, ... }: {
          boot = {
            loader.systemd-boot.memtest86.enable = true;
            # Allow coolercontrol to control motherboard fans.
            extraModulePackages = [ config.boot.kernelPackages.nct6687d ];
            kernelModules = [ "nct6687" ];
            blacklistedKernelModules = [ "nct6683" ];
          };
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
          den.aspects.sensor-log
        ];
      };
    };
  };
}
