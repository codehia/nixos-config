{ den, ... }:
{
  den.aspects.desktop-host = {
    includes = [
      den.aspects.base-system
      den.aspects.graphical-session
      den.aspects.tailscale
      den.aspects.desktop-services
      den.aspects.avatar
      den.aspects.dev-tools
    ];
  };
}
