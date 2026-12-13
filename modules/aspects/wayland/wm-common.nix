# Settings shared by every WM. Users on a host with den.aspects.wm-sessions (via
# graphical-session) get den.aspects.wm-configs through the policy below, so this
# applies whichever compositor is picked at the greeter.
{ den, ... }:
{
  den.aspects = {
    # Electron/Chromium apps run natively on Wayland under all compositors.
    wm-configs.homeManager.home.sessionVariables.NIXOS_OZONE_WL = "1";
  };

  den.schema.user.includes = [
    (den.lib.policy.when ({ host, ... }: host.hasAspect den.aspects.wm-sessions) {
      includes = [ den.aspects.wm-configs ];
    })
  ];
}
