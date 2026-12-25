{ den, lib, ... }:
{
  den.quirks.keybinds = {
    description = "Keybinds shared by every WM";
    type = lib.types.submodule {
      options = {
        mods = lib.mkOption {
          type = lib.types.enum [
            "none"
            "super"
            "super+shift"
          ];
        };
        key = lib.mkOption { type = lib.types.str; };
        cmd = lib.mkOption { type = lib.types.str; };
        desc = lib.mkOption { type = lib.types.str; };
      };
    };
  };

  den.aspects.graphical-session.homeManager.home.sessionVariables.NIXOS_OZONE_WL = "1";
}
