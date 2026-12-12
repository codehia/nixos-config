# CoolerControl — fan/pump control daemon (coolercontrold) + GUI.
# Usage: den.aspects.coolercontrol (host-side)
# Fan-controller kernel drivers are hardware facts and live in the host aspect.
{
  den.aspects.coolercontrol.nixos =
    { pkgs, ... }:
    {
      programs.coolercontrol.enable = true;
      # GUI at login; it is also the tray icon.
      systemd.user.services.coolercontrol-gui = {
        description = "CoolerControl GUI";
        wantedBy = [ "graphical-session.target" ];
        partOf = [ "graphical-session.target" ];
        after = [
          "graphical-session.target"
          "dms.service" # DMS sets the dark color-scheme the GUI follows
        ];
        # Session QT_QPA_PLATFORMTHEME=kvantum names no platform-theme plugin, so the
        # GUI never sees the dark color-scheme; gtk3 follows the GTK theme + color-scheme.
        # Fallback if it misbehaves: "xdgdesktopportal" (also tested dark).
        environment.QT_QPA_PLATFORMTHEME = "gtk3";
        serviceConfig.ExecStart = "${pkgs.coolercontrol.coolercontrol-gui}/bin/coolercontrol";
      };
    };
}
