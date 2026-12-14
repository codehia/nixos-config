{ den, lib, ... }:
{
  den.aspects.tailscale = {
    # Tailnet operator: may run `tailscale` without sudo.
    # Defaults to the greeter's autologin user (schema.nix); a host can override it.
    settings.operator = lib.mkOption {
      type = lib.types.str;
      description = "User set as tailscale --operator.";
    };

    nixos =
      {
        config,
        host,
        pkgs,
        ...
      }:
      {
        services.tailscale = {
          enable = true;
          package = pkgs.unstable.tailscale;
          openFirewall = true;
          extraSetFlags = [ "--operator=${host.settings.tailscale.operator}" ];
        };
        networking.firewall = {
          trustedInterfaces = [ "tailscale0" ];
          checkReversePath = "loose";
        };
        # Whoever logs in through the greeter becomes the tailnet operator.
        security.pam.services.greetd.rules.session.tailscale-operator = {
          order = 12000;
          control = "optional";
          modulePath = "${pkgs.pam}/lib/security/pam_exec.so";
          args = [
            "${pkgs.runtimeShell}"
            "-c"
            "${config.services.tailscale.package}/bin/tailscale set --operator=$PAM_USER"
          ];
        };
      };

    # Trayscale tray icon at login via XDG autostart (the official `tailscale systray`
    # has no Taildrop send). Every user gets it; Trayscale, the Nautilus extension and
    # `tailscale file get` work fully only for the operator.
    tray.homeManager =
      {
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
      {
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

  den.schema.user.includes = [
    (den.lib.policy.when ({ host, ... }: host.hasAspect den.aspects.tailscale) {
      includes = [ den.aspects.tailscale.tray ];
    })
  ];
}
