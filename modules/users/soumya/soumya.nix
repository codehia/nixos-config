# User aspect — defines the "soumya" user identity and selects feature aspects.
# Soumya is the primary user on workstation and a secondary user on thinkpad.
# The login password secret is set per user on the host side (secrets.nix).
{ den, ... }:
{
  den.aspects.soumya = {
    includes = [
      den.aspects.base-user
      den.aspects.work
    ];

    provides.to-hosts.nixos.systemd.tmpfiles.settings.avatars = {
      "/var/lib/AccountsService/icons/soumya"."L+".argument = "${./soumya.jpg}";
      "/var/lib/AccountsService/users/soumya"."f+" = {
        mode = "0600";
        argument = ''
          [User]
          Icon=/var/lib/AccountsService/icons/soumya
        '';
      };
    };

    user = {
      extraGroups = [ "greeter" ];
      description = "Soumyaranjan Acharya";
      openssh.authorizedKeys.keys = [
        "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIIv1y8DzCwaUGK6DO+64qjctEC1Aia0LW/jhLhrYGSUB soumya@workstation"
        "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIF8QcSgwXXrWmVdjcDcKZbBPkQWybWAZih/8YjFno+cK dev@sacharya.dev"
      ];
    };

    homeManager =
      { config, pkgs, ... }:
      let
        apps = "${config.home.profileDirectory}/share/applications";
        # -a with Tuta's runAsTrayApp setting starts it hidden in the tray.
        tutaHidden = pkgs.makeDesktopItem {
          name = "tutanota-desktop";
          desktopName = "Tuta";
          exec = "tutanota-desktop -a";
        };
        # -i: start in the tray.
        remminaTray = pkgs.makeDesktopItem {
          name = "remmina-tray";
          desktopName = "Remmina";
          exec = "remmina -i";
        };
      in
      {
        programs.git.settings.user = {
          name = "Soumyaranjan Acharya";
          email = "";
        };

        # Work apps at login via XDG autostart (packages: den.aspects.work, dev-tools).
        xdg.autostart = {
          enable = true;
          entries = [
            "${tutaHidden}/share/applications/tutanota-desktop.desktop"
            "${apps}/com.github.dagmoller.whatsapp-electron.desktop"
            "${remminaTray}/share/applications/remmina-tray.desktop"
          ];
        };

        # Electron registers its tray icon once at launch; DMS (Type=notify) reports
        # ready only after its StatusNotifierWatcher is up.
        xdg.configFile."systemd/user/app-@autostart.service.d/after-dms.conf".text = ''
          [Unit]
          After=dms.service
        '';
      };
  };
}
