{
  den.aspects.coolercontrol.nixos = { pkgs, ... }: {
    programs.coolercontrol.enable = true;
    systemd.user.services.coolercontrol-gui = {
      description = "CoolerControl GUI";
      wantedBy = [ "graphical-session.target" ];
      partOf = [ "graphical-session.target" ];
      after = [
        "graphical-session.target"
        "dms.service"
      ];
      # Makes the GUI use the dark theme.
      environment.QT_QPA_PLATFORMTHEME = "gtk3";
      serviceConfig.ExecStart = "${pkgs.coolercontrol.coolercontrol-gui}/bin/coolercontrol";
    };
  };
}
