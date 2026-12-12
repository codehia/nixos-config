# Mullvad VPN — enables the service and allowlists unfree packages.
{ den, ... }:
{
  den.aspects.mullvad = {
    nixos =
      { pkgs, ... }:
      {
        services.mullvad-vpn = {
          enable = true;
          gui.enable = true;
        };
      };

    includes = [
      (den.batteries.unfree [
        "mullvad"
        "mullvad-vpn"
      ])
    ];
  };
}
