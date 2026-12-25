{ den, ... }:
{
  den.aspects.gaming = {
    provides.to-hosts.nixos = {
      programs = {
        steam = {
          enable = true;
          remotePlay.openFirewall = true;
        };
        gamemode.enable = true;
      };
    };

    includes = [
      (den.batteries.unfree [
        "steam"
        "steam-unwrapped"
      ])
    ];
  };
}
