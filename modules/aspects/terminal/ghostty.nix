{
  den.aspects.terminal = {
    keybinds = [
      {
        mods = "super+shift";
        key = "Return";
        cmd = "ghostty";
        desc = "Terminal";
      }
    ];

    homeManager =
      { pkgs, ... }:
      {
        programs.ghostty = {
          package = pkgs.unstable.ghostty;
          enable = true;
          installBatSyntax = true;
          systemd.enable = true;
          settings = {
            font-family = "JetBrainsMono Nerd Font,JetBrainsMono NF";
            font-size = 14;
            cursor-style = "block";
            cursor-style-blink = false;
            shell-integration-features = "no-cursor";
            window-padding-balance = true;
            window-decoration = false;
            gtk-single-instance = true; # route every `ghostty` to the clean systemd service
            keybind = "ctrl+enter=unbind";
          };
        };
      };
  };
}
