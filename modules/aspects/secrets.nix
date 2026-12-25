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

  den.aspects.secrets = {
    includes = [
      den.aspects.secrets.sops
      den.aspects.secrets.user-password
    ];

    sops.nixos = {
      imports = [ inputs.sops-nix.nixosModules.sops ];
      sops.age.sshKeyPaths = [ "/etc/ssh/ssh_host_ed25519_key" ];
    };

    user-password =
      { user, ... }:
      let
        sopsFile = ../../secrets + "/${user.userName}.yaml";
      in
      lib.optionalAttrs (builtins.pathExists sopsFile) {
        nixos = { config, ... }: {
          sops.secrets."${user.userName}_password" = {
            inherit sopsFile;
            key = "user_password";
            neededForUsers = true;
          };
          users.users.${user.userName}.hashedPasswordFile =
            config.sops.secrets."${user.userName}_password".path;
        };
      };

    nixos = { pkgs, ... }: {
      environment.systemPackages = with pkgs; [
        age
        ssh-to-age
        sops
      ];
    };

    homeManager = { config, ... }: {
      imports = [ inputs.sops-nix.homeManagerModules.sops ];
      sops = {
        age.sshKeyPaths = [ "${config.home.homeDirectory}/.ssh/id_ed25519" ];
      };
    };
  };
}
