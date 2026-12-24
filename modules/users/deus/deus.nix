# User aspect — defines the "deus" user identity and selects all feature aspects.
#
# Feature aspects live here so their homeManager config flows to deus's home.
# Host-specific additions live in den.aspects."deus@<host>" (hosts/<host>/default.nix).
# The login password secret is set per user on the host side (secrets.nix).
{ den, ... }:
{
  den.aspects.deus = {
    includes = with den.aspects; [
      base-user
      personal-apps
      media
      zoom
      qbittorrent
      gaming
      claude-code
    ];
    homeManager.programs.git.settings.user = {
      name = "codehia";
      email = "dev@sacharya.dev";
    };
  };
}
