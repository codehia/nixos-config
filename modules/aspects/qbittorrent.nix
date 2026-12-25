{
  den.aspects.qbittorrent = {
    provides.to-hosts.nixos = {
      networking.firewall = {
        allowedTCPPorts = [ 7498 ];
        allowedUDPPorts = [ 7498 ];
      };
    };

    homeManager = { pkgs, ... }: {
      home.packages = [ pkgs.qbittorrent ];
    };
  };
}
