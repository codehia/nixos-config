# User aspect — defines the "soumya" user identity and selects feature aspects.
# Soumya is the primary user on workstation and a secondary user on thinkpad.
# The login password secret is set per user on the host side (secrets.nix).
{ den, ... }:
{
  den.aspects.soumya = {
    includes = with den.aspects; [
      base-user
      work
      claude-code
      music
    ];

    homeManager.programs.git.settings.user = {
      name = "Soumyaranjan Acharya";
      email = "dev@sacharya.dev";
    };
  };
}
