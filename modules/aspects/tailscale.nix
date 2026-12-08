{
  den.aspects.tailscale = {
    nixos =
      { pkgs, ... }:
      {
        services.tailscale = {
          enable = true;
          package = pkgs.unstable.tailscale;
          openFirewall = true;
          extraSetFlags = [ "--operator=deus" ];
        };
        networking.firewall = {
          trustedInterfaces = [ "tailscale0" ];
          checkReversePath = "loose";
        };
      };

    # Tray icon at login via XDG autostart: runs with the session environment,
    # so "More settings" can open the browser (tailscale/tailscale#17656).
    # deus only: the tray needs the operator user set above.
    provides.deus.homeManager =
      {
        pkgs,
        osConfig,
        config,
        ...
      }:
      let
        tailscaleBin = "${osConfig.services.tailscale.package}/bin/tailscale";
        tray = pkgs.makeDesktopItem {
          name = "tailscale-systray";
          desktopName = "Tailscale tray";
          exec = "${tailscaleBin} systray";
        };
      in
      {
        xdg.autostart = {
          enable = true;
          entries = [ "${tray}/share/applications/tailscale-systray.desktop" ];
        };
        systemd.user.services.taildrop-receive = {
          Unit = {
            Description = "Taildrop Automatic Receiver";
            After = [ "network-online.target" ];
          };
          Service = {
            ExecStart = "${tailscaleBin} file get --loop ${config.xdg.userDirs.download}";
            Restart = "always";
            RestartSec = 5;
          };
          Install = {
            WantedBy = [ "default.target" ];
          };
        };
      };
  };
}
