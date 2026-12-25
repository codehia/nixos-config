{ lib, den, ... }:
{
  den = {
    reservedKeys = [ "settings" ];

    migrations.user-host-content.acknowledged = true;

    schema = {
      host = {
        isStrict = true;

        includes = [
          den.batteries.mutual-provider
          (den.batteries.import-tree.provides.host ./hosts)
        ];

        options.settings = lib.mkOption {
          type = import ./_settings-type.nix { inherit den lib; };
          default = { };
          description = "Per-aspect typed settings (host.settings.<aspect path>.<name>).";
        };
      };

      user = {
        isStrict = true;

        config.classes = lib.mkDefault [
          "user"
          "homeManager"
        ];

        includes = [ den.batteries.host-aspects ];
      };
    };
  };
}
