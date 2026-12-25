{
  den.aspects.hyprland = {
    homeManager = { pkgs, lib, ... }: {
      home.packages = [ pkgs.playerctl ];

      services.hypridle = {
        enable = true;
        settings = {
          general = {
            before_sleep_cmd = "${pkgs.playerctl}/bin/playerctl -a pause";
            on_lock_cmd = "${pkgs.playerctl}/bin/playerctl -a pause";
          };
        };
      };

      systemd.user.services.hypridle.Unit.ConditionEnvironment = lib.mkForce [
        "WAYLAND_DISPLAY"
        "XDG_CURRENT_DESKTOP=Hyprland"
      ];
    };
  };
}
