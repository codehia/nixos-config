# Settings shared by every WM, whichever compositor is picked at the greeter.
{ den, lib, ... }:
{
  # Aspects emit `keybinds`; each WM aspect turns the list into its own bind syntax.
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
        key = lib.mkOption { type = lib.types.str; }; # keysym
        cmd = lib.mkOption { type = lib.types.str; };
        desc = lib.mkOption { type = lib.types.str; }; # shown in the DMS cheatsheet
      };
    };
  };

  # Electron/Chromium apps run natively on Wayland under all compositors.
  den.aspects.graphical-session.homeManager.home.sessionVariables.NIXOS_OZONE_WL = "1";
}
