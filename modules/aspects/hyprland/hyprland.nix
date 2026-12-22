# Hyprland compositor — base config, packages, and settings.
# hypridle.nix also defines den.aspects.hyprland; den merges the two.
#
# The compositor itself is system-level (nixos block) so the session registers with
# services.displayManager.sessionPackages and appears in the greeter.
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
          # Greeter entries: the package ships hyprland.desktop (bare start-hyprland, no
          # UWSM -> no graphical-session.target, DMS never starts) and
          # hyprland-uwsm.desktop ("Hyprland (uwsm-managed)"). Hide the bare one and
          # name the UWSM one "Hyprland". uwsm refuses Hidden entries, so the UWSM entry
          # starts start-hyprland by path instead of via hyprland.desktop.
          # mkBefore: first package wins in the session dir (lndir keeps existing links),
          # and that dir precedes /run/current-system/sw/share in XDG_DATA_DIRS.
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
          # uwsm prints its startup steps on the VT at every login; 1 hides them, warnings stay (man uwsm)
          environment.sessionVariables.UWSM_SILENT_START = "1";
        };

      homeManager =
        {
          config,
          keybinds,
          lib,
          osConfig,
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
          # Export HM session variables into the UWSM environment so systemd
          # services (DMS, etc.) inherit PATH and other HM-set vars.
          # The guard must be unset first: it is already =1 in the login chain's
          # environment, so sourcing alone is a no-op and nothing (NIXOS_OZONE_WL
          # included) reaches the systemd activation environment — DMS-launched
          # Electron apps then silently fall back to XWayland.
          xdg.configFile = {
            "uwsm/env".text = ''
              unset __HM_SESS_VARS_SOURCED
              . ${config.home.sessionVariablesPackage}/etc/profile.d/hm-session-vars.sh
            '';
            # Hyprland 0.57 reads only hyprland.lua (Lua config); hand-written, see hyprland.lua.
            "hypr/hyprland.lua".source = ./hyprland.lua;
            # Packages this user has installed; hyprland.lua skips scratchpads whose app is missing.
            "hypr/installed.lua".text =
              "return " + lua (lib.genAttrs (map lib.getName config.home.packages) (_: true));
            # Screen sharing: pre-tick "Allow a restore token" in the picker, so one pick can cover a
            # whole share; show the mouse pointer when the app doesn't choose (browsers); cap at 60 fps.
            "hypr/xdph.conf".text = ''
              screencopy {
                allow_token_by_default = true
                cursor_mode = 2
                max_fps = 60
              }
            '';
            # Loaded by hyprland.lua; the DMS cheatsheet follows the require too.
            "hypr/shared-keybinds.lua".text = lib.concatMapStrings (bind: bindLine bind + "\n") keybinds;
          };
          home.packages = with pkgs; [
            # nixpkgs grimblast depends on nixpkgs hyprland (a 2nd Hyprland); use the session's.
            (grimblast.override { hyprland = osConfig.programs.hyprland.package; })
            satty
            wl-clipboard
          ];
        };
    };
  };
}
