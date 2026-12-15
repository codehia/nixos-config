# Greeter aspect: greetd session manager.
# Hosts set settings.greetd.user. initial_session auto-logs `user` into
# `session` (a command whose binary is in /run/current-system/sw/bin).
{ den, lib, ... }:
{
  den.aspects.greetd = {
    settings = {
      user = lib.mkOption {
        type = lib.types.str;
        description = "User greetd auto-logs into on boot.";
      };
      session = lib.mkOption {
        type = lib.types.str;
        # The greeter's "Hyprland" entry (hyprland.nix); uwsm re-reads its args.
        default = "uwsm start hyprland-uwsm.desktop";
        description = "Auto-login session: a command whose binary is in /run/current-system/sw/bin.";
      };
    };

    includes = [ den.aspects.greetd.autologin ];

    # default_session (the greeter after logout) comes from dms-greeter (dms.nix).
    nixos.services.greetd.enable = true;

    # Autologin on boot.
    autologin.nixos =
      { host, ... }:
      {
        services.greetd.settings.initial_session = {
          command = "/run/current-system/sw/bin/${host.settings.greetd.session}";
          inherit (host.settings.greetd) user;
        };
      };
  };
}
