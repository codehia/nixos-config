{ den, ... }:
{
  den.aspects.cli-utils = {
    includes = [ (den.batteries.unfree [ "unrar" ]) ];
    homeManager = { pkgs, ... }: {
      home.packages = with pkgs; [
        zip
        xz
        unzip
        p7zip
        unrar

        file
        which
        tree
        gnused
        gnutar
        gawk
        zstd

        libnotify

        parallel

        mtr
        iperf3
        dnsutils
        ldns
        aria2
        socat
        nmap
        ipcalc

        reptyr
      ];
    };
  };
}
