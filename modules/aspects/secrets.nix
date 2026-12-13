{
  den,
  inputs,
  lib,
  ...
}:
{
  flake-file.inputs.sops-nix = {
    url = "github:Mic92/sops-nix";
    inputs.nixpkgs.follows = "nixpkgs";
  };

  # Placed on hosts (system/base.nix); the homeManager part goes to every user of the host.
  den.aspects.secrets = {
    includes = [
      den.aspects.secrets.sops
      den.aspects.secrets.user-password
    ];

    # The sops-nix NixOS module and the host key it decrypts with. Every aspect that
    # sets sops.secrets includes this (ssh, nix-config); den applies it once.
    sops.nixos = {
      imports = [ inputs.sops-nix.nixosModules.sops ];
      sops.age.sshKeyPaths = [ "/etc/ssh/ssh_host_ed25519_key" ];
    };

    # Login password per user, from secrets/<user>.yaml. Host-side, per user: den fans
    # this `{ user, ... }` aspect out once per user on the host and lands its nixos
    # there. Skipped for a user without secrets/<user>.yaml.
    user-password =
      { user, ... }:
      let
        sopsFile = ../../secrets + "/${user.userName}.yaml";
      in
      lib.optionalAttrs (builtins.pathExists sopsFile) {
        nixos =
          { config, ... }:
          {
            sops.secrets."${user.userName}_password" = {
              inherit sopsFile;
              key = "user_password";
              neededForUsers = true;
            };
            users.users.${user.userName}.hashedPasswordFile =
              config.sops.secrets."${user.userName}_password".path;
          };
      };

    nixos =
      { pkgs, ... }:
      {
        environment.systemPackages = with pkgs; [
          age
          ssh-to-age
          sops
        ];
      };

    users.homeManager =
      { config, ... }:
      {
        imports = [ inputs.sops-nix.homeManagerModules.sops ];
        sops = {
          age.sshKeyPaths = [ "${config.home.homeDirectory}/.ssh/id_ed25519" ];
        };
      };
  };

  den.schema.user.includes = [
    (den.lib.policy.when ({ host, ... }: host.hasAspect den.aspects.secrets) {
      includes = [ den.aspects.secrets.users ];
    })
  ];
}
