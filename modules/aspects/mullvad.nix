{ den, ... }: {
  den.aspects.mullvad = {
    includes = [
      (den.batteries.unfree [
        "mullvad"
        "mullvad-vpn"
      ])
    ];

    nixos = {
      services.mullvad-vpn = {
        enable = true;
        gui.enable = true;
      };
    };

  };
}
