# Schema — den entity kinds (hosts, users) and what applies to every entity of a kind.
#
# Per-host tunables live on the aspect that uses them (den's settings pattern):
# an aspect declares `settings.<name> = lib.mkOption { … }`, a host sets
# `settings.<aspect>.<name>`, the aspect reads `host.settings.<aspect>.<name>`.
{ lib, den, ... }:
{
  den = {
    # `settings` on an aspect is structural (option declarations), not class content.
    reservedKeys = [ "settings" ];

    # den #694 end state: a user's own nixos content stays with the user. User → host
    # content goes through `provides.to-hosts` (delivered by mutual-provider).
    migrations.user-host-content.acknowledged = true;

    schema = {
      host = {
        # Closed host entities: a mistyped top-level host key is an error, not ignored.
        isStrict = true;

        includes = [
          den.batteries.mutual-provider
          # hosts/<name>/_nixos/*.nix: hardware and disko modules of each host.
          (den.batteries.import-tree.provides.host ./hosts)
        ];

        options.settings = lib.mkOption {
          type = import ./_settings-type.nix { inherit den lib; };
          default = { };
          description = "Per-aspect typed settings (host.settings.<aspect path>.<name>).";
        };
      };

      user = {
        # Closed user entities: a mistyped user key is an error, not ignored.
        isStrict = true;

        # Default all users to the user and homeManager classes unless explicitly overridden.
        # CRITICAL: without homeManager no user has the homeManager class, so home-manager.enable defaults to false.
        config.classes = lib.mkDefault [
          "user"
          "homeManager"
        ];

        # Every user gets the user and homeManager content of the aspects on their host.
        includes = [ den.batteries.host-aspects ];
      };
    };
  };
}
