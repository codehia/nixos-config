# User aspect — defines the "deus" user identity and selects all feature aspects.
#
# Feature aspects live here so their homeManager config flows to deus's home.
# Host-specific additions live in den.aspects."deus@<host>" (hosts/<host>/default.nix).
# The login password secret is set per user on the host side (secrets.nix).
{ den, ... }:
{
  den.aspects.deus = {
    includes = [
      den.aspects.base-user
      den.aspects.personal-apps
      den.aspects.media
      den.aspects.zoom
      den.aspects.qbittorrent
    ];

    provides.to-hosts.nixos.systemd.tmpfiles.settings.avatars = {
      "/var/lib/AccountsService/icons/deus"."L+".argument = "${./deus.jpg}";
      "/var/lib/AccountsService/users/deus".f = {
        mode = "0600";
        argument = ''
          [User]
          Icon=/var/lib/AccountsService/icons/deus
        '';
      };
    };

    user = {
      extraGroups = [ "greeter" ];
      description = "Soumyaranjan Acharya";
      openssh.authorizedKeys.keys = [
        "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIF8QcSgwXXrWmVdjcDcKZbBPkQWybWAZih/8YjFno+cK dev@sacharya.dev"
        "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIIv1y8DzCwaUGK6DO+64qjctEC1Aia0LW/jhLhrYGSUB soumya@workstation"
      ];
    };

    homeManager.programs.git.settings.user = {
      name = "codehia";
      email = "dev@sacharya.dev";
    };
  };
}
