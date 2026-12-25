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
    ];
    homeManager.programs.git.settings.user = {
      name = "codehia";
      email = "dev@sacharya.dev";
    };
  };
}
