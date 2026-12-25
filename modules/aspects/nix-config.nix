{ den, ... }:
{
  den.aspects.nix-config = {
    includes = [ den.aspects.secrets.sops ];

    nixos =
      {
        host,
        pkgs,
        config,
        lib,
        ...
      }:
      {
        # github token to avoid rate limits during switch
        sops.secrets.GITHUB_ACCESS_TOKEN = {
          sopsFile = ../../secrets/common.yaml;
          mode = "0444";
        };

        # Secret format: "access-tokens = github.com=<token>"
        nix.extraOptions = ''
          !include ${config.sops.secrets.GITHUB_ACCESS_TOKEN.path}
        '';

        environment.binsh = "${pkgs.bash}/bin/bash";
        nix = {
          settings = {
            download-buffer-size = 500 * 1024 * 1024;
            experimental-features = [
              "nix-command"
              "flakes"
            ];
            substituters = [
              "https://nix-community.cachix.org"
              "https://devenv.cachix.org"
            ];
            trusted-public-keys = [
              "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
              "devenv.cachix.org-1:w1cLUi8dv3hnoSPGAuibQv+f9TZLr6cv/Hm9XgU50cw="
            ];
            auto-optimise-store = true;
            use-xdg-base-directories = true;
            trusted-users = map (user: user.userName) (lib.attrValues host.users);
            http-connections = 50;
            max-substitution-jobs = 128;
            fallback = true;
          };
        };
      };
  };
}
