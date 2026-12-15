# Greeter avatar per user, from users/<name>/<name>.jpg. Host-side: den fans this
# `{ user, ... }` aspect out once per user on the host.
{
  den.aspects.avatar =
    { user, ... }:
    let
      name = user.userName;
      icon = "/var/lib/AccountsService/icons/${name}";
    in
    {
      nixos.systemd.tmpfiles.settings.avatars = {
        ${icon}."L+".argument = "${./. + "/${name}/${name}.jpg"}";
        "/var/lib/AccountsService/users/${name}"."f+" = {
          mode = "0600";
          argument = ''
            [User]
            Icon=${icon}
          '';
        };
      };
    };
}
