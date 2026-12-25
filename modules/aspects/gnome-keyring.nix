{
  den.aspects.gnome-keyring = {
    nixos = { pkgs, lib, ... }: {
      services.gnome.gnome-keyring.enable = true;
      security.pam = {
        services = {
          greetd = {
            enableGnomeKeyring = true;
            # Order below pam_gnome_keyring (10100) for auto-login.
            rules.session.fde_boot_pw = {
              order = 10000;
              enable = true;
              control = "optional";
              modulePath = "${pkgs.pam_fde_boot_pw}/lib/security/pam_fde_boot_pw.so";
              args = [ "inject_for=gkr" ];
            };
          };
          greetd-password.enableGnomeKeyring = true;
          passwd.enableGnomeKeyring = true;
        };
      };
      # Allow greetd to read LUKS passphrase from boot.
      systemd.services.greetd.serviceConfig.KeyringMode = lib.mkForce "inherit";
    };
  };
}
