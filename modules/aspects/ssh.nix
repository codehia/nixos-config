# SSH service and user key management.
# User key (ssh_user_ed25519_key): sourced from secrets/<username>.yaml → ~/.ssh/id_ed25519
# Placed via system-level sops (NixOS activation) — reliable on every boot for all users.
{ den, lib, ... }:
{
  den.aspects.ssh = {
    nixos.services.openssh.enable = true;
    includes = [
      den.aspects.secrets.sops
      den.aspects.ssh.user-key
    ];

    # Host-side, per user: den fans this `{ user, ... }` aspect out once per user on
    # the host. Skipped for a user without secrets/<user>.yaml.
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
