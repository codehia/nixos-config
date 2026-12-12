# Settings shared by every WM. den.aspects.wm-sessions (on the host via graphical-session)
# delivers den.aspects.wm-configs to the host's users, so this applies whichever
# compositor is picked at the greeter.
{ den, ... }:
{
  den.aspects = {
    wm-sessions.provides.to-users.includes = [ den.aspects.wm-configs ];

    # Electron/Chromium apps run natively on Wayland under all compositors.
    wm-configs.homeManager.home.sessionVariables.NIXOS_OZONE_WL = "1";
  };
}
