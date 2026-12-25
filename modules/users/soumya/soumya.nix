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
