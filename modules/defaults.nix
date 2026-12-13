# Global defaults — config applied to every host and user.
# den.default sets baseline NixOS and home-manager options across all hosts.
{ den, lib, ... }: {
  den = {
    default = {
      nixos = {
        system.stateVersion = lib.mkDefault "26.11";
        time.timeZone = "Asia/Kolkata";
        i18n = {
          defaultLocale = "en_US.UTF-8";
          extraLocales = [ "all" ];
        };
      };
      homeManager.home.stateVersion = lib.mkDefault "26.11";
      includes = with den.batteries; [
        define-user
        hostname
        inputs'
      ];
    };
  };
}
