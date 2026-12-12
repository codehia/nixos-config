# Steam + gamemode. A user aspect, included per host via den.aspects."<user>@<host>", so
# it lands on the user who games; provides.to-hosts carries the system part.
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
