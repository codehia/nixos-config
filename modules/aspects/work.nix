{ den, ... }:
{
  den.aspects.work = {
    includes = [
      den.aspects.zoom
      (den.batteries.unfree [ "slack" ])
    ];
    homeManager =
      { pkgs, lib, ... }:
      let
        inherit (pkgs.unstable) appimageTools;
        tuta = pkgs.unstable.tutanota-desktop.override {
          appimageTools = lib.mergeAttrs appimageTools {
            wrapType2 =
              args:
              appimageTools.wrapType2 (
                lib.mergeAttrs args {
                  extraPkgs =
                    fhsPkgs: with fhsPkgs; [
                      libsecret
                      libnotify
                    ];
                }
              );
          };
        };
      in
      {
        home.packages = with pkgs; [
          slack
          whatsapp-electron
          tuta
        ];
      };
  };
}
