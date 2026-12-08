# GUI file manager — Nautilus with archive integration and USB auto-mount.
{
  den.aspects.desktop-apps = {
    homeManager =
      { pkgs, ... }:
      {
        home.packages = with pkgs; [
          nautilus
          file-roller
        ];

        dconf.settings."org/gnome/nautilus/preferences".fts-enabled = false;

        services.udiskie = {
          enable = true;
          automount = true;
          notify = false;
          tray = "never";
        };
      };
  };
}
