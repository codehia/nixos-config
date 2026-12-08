{
  den.aspects.tailscale = {
    nixos =
      { pkgs, config, ... }:
      {
        services.tailscale = {
          enable = true;
          package = pkgs.unstable.tailscale;
          openFirewall = true;
          # Operator = the host's autologin user (greetd), so it can run Trayscale/Taildrop without root.
          extraSetFlags = [ "--operator=${config.services.greetd.settings.initial_session.user}" ];
        };
        networking.firewall = {
          trustedInterfaces = [ "tailscale0" ];
          checkReversePath = "loose";
        };
      };

    # Trayscale tray icon at login via XDG autostart (the official `tailscale systray`
    # has no Taildrop send). Operator user only: Trayscale, the Nautilus extension and
    # `tailscale file get` need operator rights.
    provides.to-users.homeManager =
      {
        lib,
        pkgs,
        osConfig,
        config,
        ...
      }:
      let
        tailscaleBin = "${osConfig.services.tailscale.package}/bin/tailscale";
        tray = pkgs.makeDesktopItem {
          name = "trayscale-tray";
          desktopName = "Trayscale tray";
          exec = "${pkgs.unstable.trayscale}/bin/trayscale --hide-window";
        };
        nautilusTaildrop = pkgs.fetchFromGitHub {
          owner = "bahorn";
          repo = "nautilus-taildrop";
          rev = "8d50273a2fae863267321eba67932ae947ed467e";
          hash = "sha256-dOT4wjhXpD6kUxaJ0hjJz4czaWl2KDgUELE3svREAag=";
        };
      in
      lib.mkIf (config.home.username == osConfig.services.greetd.settings.initial_session.user) {
        # unstable to match the unstable tailscaled; stable 0.18.9 gets "400 Bad Request" from it.
        home.packages = [ pkgs.unstable.trayscale ];
        xdg.autostart = {
          enable = true;
          entries = [ "${tray}/share/applications/trayscale-tray.desktop" ];
        };

        # Nautilus right-click "Taildrop" submenu listing online peers.
        home.sessionVariables.NAUTILUS_4_EXTENSION_DIR = "${pkgs.nautilus-python}/lib/nautilus/extensions-4";
        xdg.dataFile."nautilus-python/extensions/taildrop.py".source = "${nautilusTaildrop}/taildrop.py";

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
