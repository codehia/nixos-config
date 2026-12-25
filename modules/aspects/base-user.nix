{ den, ... }:
{
  den.aspects.base-user = {
    user = {
      extraGroups = [
        "video"
        "greeter"
      ];
      description = "Soumyaranjan Acharya";
      openssh.authorizedKeys.keys = [
        "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIF8QcSgwXXrWmVdjcDcKZbBPkQWybWAZih/8YjFno+cK dev@sacharya.dev"
        "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIIv1y8DzCwaUGK6DO+64qjctEC1Aia0LW/jhLhrYGSUB soumya@workstation"
      ];
    };

    includes = [
      den.batteries.primary-user
      (den.batteries.user-shell "fish")

      den.aspects.terminal

      den.aspects.vcs
      den.aspects.nvim

      den.aspects.browser

      den.aspects.shell-tools
      den.aspects.tui
      den.aspects.cli-utils
      den.aspects.desktop-apps
    ];
  };
}
