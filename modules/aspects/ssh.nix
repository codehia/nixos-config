{ den, lib, ... }:
{
  den.aspects.ssh = {
    nixos.services.openssh.enable = true;
    includes = [
      den.aspects.secrets.sops
      den.aspects.ssh.user-key
    ];

    # Install the SSH key of each user that has a secrets file.
    user-key =
      { user, ... }:
      let
        sopsFile = ../../secrets + "/${user.userName}.yaml";
      in
      lib.optionalAttrs (builtins.pathExists sopsFile) {
        nixos = {
          systemd.tmpfiles.rules = [
            "d /home/${user.userName}/.ssh 0700 ${user.userName} users -"
          ];
          sops.secrets."ssh-${user.userName}" = {
            inherit sopsFile;
            key = "ssh_user_ed25519_key";
            path = "/home/${user.userName}/.ssh/id_ed25519";
            owner = user.userName;
            mode = "0600";
          };
        };
      };
  };
}
