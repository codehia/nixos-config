# Global defaults — config applied to every host and user.
# den.default sets baseline NixOS and home-manager options across all hosts.
{ den, lib, ... }:
let
  trustedUsers = { user, ... }: { nixos.nix.settings.trusted-users = [ user.userName ]; };
in
{
  den = {
    default = {
      nixos = {
        system.stateVersion = lib.mkDefault "26.05"; # install release; never bump on upgrade
        time.timeZone = "Asia/Kolkata";
        i18n = {
          defaultLocale = "en_US.UTF-8";
          extraLocales = [ "all" ];
        };
      };
      homeManager.home.stateVersion = lib.mkDefault "26.05";
      includes = [
        den.batteries.define-user
        den.batteries.hostname
        den.batteries.inputs'
        trustedUsers
      ];
    };
  };
}
