{ den, ... }:
{
  den.aspects = {
    hyprland = {
      nixos =
        {
          config,
          lib,
          pkgs,
          ...
        }:
        let
          inherit (config.programs) hyprland uwsm;
          # Override the Hyprland session for UWSM, with a cleaner name in the greeter.
          hyprlandSessions =
            pkgs.runCommand "hyprland-sessions" { passthru.providedSessions = [ "hyprland-uwsm" ]; }
              ''
                d=$out/share/wayland-sessions
                mkdir -p $d
                { cat ${hyprland.package}/share/wayland-sessions/hyprland.desktop; echo Hidden=true; } > $d/hyprland.desktop
                cat > $d/hyprland-uwsm.desktop <<EOF
                [Desktop Entry]
                Name=Hyprland
                Comment=An intelligent dynamic tiling Wayland compositor
                Exec=${uwsm.package}/bin/uwsm start -F -e -D Hyprland -N Hyprland -- ${hyprland.package}/bin/start-hyprland
                TryExec=${uwsm.package}/bin/uwsm
                DesktopNames=Hyprland
                Type=Application
                EOF
              '';
        in
        {
          services.displayManager.sessionPackages = lib.mkBefore [ hyprlandSessions ];
          programs = {
            hyprland = {
              enable = true;
              withUWSM = true;
              package = pkgs.hyprland;
              portalPackage = pkgs.xdg-desktop-portal-hyprland;
            };
            uwsm.package = pkgs.uwsm;
          };
          environment.sessionVariables.UWSM_SILENT_START = "1";
        };

      homeManager =
        {
          config,
          keybinds,
          lib,
          pkgs,
          ...
        }:
        let
          mods = {
            none = "";
            super = "SUPER + ";
            "super+shift" = "SUPER + SHIFT + ";
          };
          lua = lib.generators.toLua { };
          bindLine =
            bind:
            "hl.bind(${
              lua (mods.${bind.mods} + bind.key)
            }, hl.dsp.exec_cmd(${lua bind.cmd}), { description = ${lua bind.desc} })";
        in
        {
          xdg.configFile = {
            "uwsm/env".text = ''
              unset __HM_SESS_VARS_SOURCED
              . ${config.home.sessionVariablesPackage}/etc/profile.d/hm-session-vars.sh
            '';
            "hypr/hyprland.lua".source = ./hyprland.lua;
            "hypr/installed.lua".text =
              "return " + lua (lib.genAttrs (map lib.getName config.home.packages) (_: true));
            "hypr/xdph.conf".text = ''
              screencopy {
                allow_token_by_default = true
                cursor_mode = 2
                max_fps = 60
              }
            '';
            "hypr/shared-keybinds.lua".text = lib.concatMapStrings (bind: bindLine bind + "\n") keybinds;
          };
          home.packages = with pkgs; [
            grimblast
            satty
            wl-clipboard
          ];
        };
    };
  };
}
