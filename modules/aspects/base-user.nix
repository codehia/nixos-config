# Base user bundle — aspects every user gets (deus, soumya).
# User-specific extras stay in modules/users/<name>.nix.
{ den, ... }:
{
  den.aspects.base-user = {
    user.extraGroups = [ "video" ]; # direct backlight write (brightnessctl udev rule)

    includes = [
      den.batteries.primary-user
      (den.batteries.user-shell "fish")

      # Terminal / shell
      den.aspects.terminal

      # Editor / dev
      den.aspects.vcs
      den.aspects.nvim

      # Browser
      den.aspects.browser

      # Packages and tools
      den.aspects.shell-tools
      den.aspects.tui
      den.aspects.cli-utils
      den.aspects.desktop-apps
    ];
  };
}
