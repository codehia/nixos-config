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
        default = "uwsm start hyprland-uwsm.desktop";
        description = "Auto-login session: a command whose binary is in /run/current-system/sw/bin.";
      };
    };

    includes = [ den.aspects.greetd.autologin ];

    nixos.services.greetd.enable = true;

    autologin.nixos = { host, ... }: {
      services.greetd.settings.initial_session = {
        command = "/run/current-system/sw/bin/${host.settings.greetd.session}";
        inherit (host.settings.greetd) user;
      };
    };
  };
}
