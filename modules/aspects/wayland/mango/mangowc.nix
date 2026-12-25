{ den, inputs, ... }:
{
  flake-file.inputs.mango = {
    url = "github:mangowm/mango";
    inputs.nixpkgs.follows = "nixpkgs";
  };

  den.aspects = {
    mangowc = {
      nixos = { pkgs, ... }: {
        imports = [ inputs.mango.nixosModules.mango ];
        programs.mango = {
          enable = true;
          package = pkgs.unstable.mango;
        };
      };

      homeManager =
        {
          lib,
          pkgs,
          osConfig,
          keybinds,
          ...
        }:
        let
          mangoMods = {
            none = "NONE";
            super = "SUPER";
            "super+shift" = "SUPER+SHIFT";
          };
          sharedBinds = map (
            b:
            "${mangoMods.${b.mods}},${if b.key == "space" then "SPACE" else b.key},spawn,${b.cmd} # ${b.desc}"
          ) keybinds;

          workspaceBinds = lib.concatMap (
            n:
            let
              s = toString n;
            in
            [
              "SUPER,${s},view,${s} # Go to workspace ${s}"
              "SUPER+SHIFT,${s},tag,${s} # Move window to workspace ${s}"
              "SUPER+CTRL,${s},tagsilent,${s} # Send window to workspace ${s} (stay)"
            ]
          ) (lib.range 1 5);

          mangoPkg = osConfig.programs.mango.package;

          # Implementation of the previous workspace command (needs view_current_to_back).
          viewPrevTag = pkgs.writeShellScript "mango-view-prev-tag" ''
            cur=$(${mangoPkg}/bin/mmsg get all-monitors \
              | ${pkgs.jq}/bin/jq -r '.monitors[0].active_tags[0] // 0')
            if [ "''${cur:-0}" -ge 1 ]; then
              exec ${mangoPkg}/bin/mmsg dispatch "view,$cur"
            fi
          '';

          # Implementation of the window stash on tag 6.
          stashToggle = pkgs.writeShellScript "mango-stash-toggle" ''
            mmsg=${mangoPkg}/bin/mmsg
            jq=${pkgs.jq}/bin/jq
            state="''${XDG_RUNTIME_DIR:-/tmp}/mango-stash-origins"

            mon=$($mmsg get all-monitors)
            tags=$(printf '%s' "$mon" | $jq -c '[.monitors[] | select(.active) | .active_tags[]]')
            cid=$(printf '%s' "$mon" | $jq -r '.monitors[] | select(.active) | .active_client.id // empty')
            [ -n "$cid" ] || exit 0

            if [ "$tags" = "[6]" ]; then
              $mmsg dispatch "view,6"
              cur=$($mmsg get all-monitors | $jq -r '.monitors[] | select(.active) | .active_tags[0] // 0')
              if [ "$cur" -lt 1 ] || [ "$cur" -gt 5 ]; then
                cur=1
                $mmsg dispatch "view,1"
              fi
              $mmsg dispatch "client,$cid,tagsilent,$cur"
              $mmsg dispatch "client,$cid,focusid"
              [ -f "$state" ] && sed -i "/^$cid /d" "$state"
            else
              client=$($mmsg get all-clients | $jq -c ".clients[] | select(.id == $cid)")
              [ -n "$client" ] || exit 0
              [ "$(printf '%s' "$client" | $jq '.is_namedscratchpad')" = "true" ] && exit 0
              origin=$(printf '%s' "$client" | $jq -r '.tags[0] // 0')
              if [ "$origin" -ge 1 ] && [ "$origin" -le 5 ]; then
                touch "$state"
                { grep -v "^$cid " "$state"; echo "$cid $origin"; } > "$state.new"
                mv "$state.new" "$state"
              fi
              $mmsg dispatch "client,$cid,tagsilent,6"
            fi
          '';

          restoreToOrigin = pkgs.writeShellScript "mango-restore-origin" ''
            mmsg=${mangoPkg}/bin/mmsg
            jq=${pkgs.jq}/bin/jq
            state="''${XDG_RUNTIME_DIR:-/tmp}/mango-stash-origins"

            cid=$($mmsg get all-monitors | $jq -r '.monitors[] | select(.active) | .active_client.id // empty')
            [ -n "$cid" ] || exit 0

            on_stash=$($mmsg get all-clients | $jq ".clients[] | select(.id == $cid) | .tags | contains([6])")
            [ "$on_stash" = "true" ] || exit 0

            origin=""
            [ -f "$state" ] && origin=$(grep "^$cid " "$state" | cut -d' ' -f2)
            if [ -n "$origin" ] && [ "$origin" -ge 1 ] && [ "$origin" -le 5 ]; then
              $mmsg dispatch "client,$cid,tag,$origin"
              sed -i "/^$cid /d" "$state"
            else
              exec ${stashToggle}
            fi
          '';

          screenshotFull = pkgs.writeShellScript "mango-screenshot-full" ''
            mkdir -p "$HOME/Pictures/Screenshots"
            ${pkgs.grim}/bin/grim - \
              | tee "$HOME/Pictures/Screenshots/$(date +%Y-%m-%d_%H-%M-%S).png" \
              | ${pkgs.wl-clipboard}/bin/wl-copy
          '';

          screenshotArea = pkgs.writeShellScript "mango-screenshot-area" ''
            mkdir -p "$HOME/Pictures/Screenshots"
            ${pkgs.grim}/bin/grim -g "$(${pkgs.slurp}/bin/slurp)" - \
              | tee "$HOME/Pictures/Screenshots/$(date +%Y-%m-%d_%H-%M-%S).png" \
              | ${pkgs.wl-clipboard}/bin/wl-copy
          '';

          screenshotAnnotate = pkgs.writeShellScript "mango-screenshot-annotate" ''
            mkdir -p "$HOME/Pictures/Screenshots"
            FILE=$(mktemp /tmp/screenshot-XXXXXX.png)
            ${pkgs.grim}/bin/grim -g "$(${pkgs.slurp}/bin/slurp)" "$FILE" \
              && ${pkgs.satty}/bin/satty --filename "$FILE" \
                --output-filename "$HOME/Pictures/Screenshots/$(date +%Y-%m-%d_%H-%M-%S).png"
            rm -f "$FILE"
          '';
        in
        {
          imports = [ inputs.mango.hmModules.mango ];

          home.packages = with pkgs; [
            grim
            slurp
            satty
            wl-clipboard
          ];

          wayland.windowManager.mango = {
            enable = true;
            package = mangoPkg;

            systemd = {
              variables = [ "--all" ];
              xdgAutostart = true;
            };

            settings = {
              gap_inner_horizontal = 7;
              gap_inner_vertical = 7;
              gap_outer_horizontal = 7;
              gap_outer_vertical = 7;

              border_px = 4;
              border_radius = 7;

              focus_color = "0x33ccffee";
              border_color = "0x595959aa";
              urgent_color = "0xff5555ff";

              blur = 1;
              blur_optimized = 1;
              blur_params_radius = 5;
              shadows = 1;
              focused_opacity = 1.0;
              unfocused_opacity = 1.0;

              animations = 1;
              animation_type_open = "zoom";
              animation_type_close = "fade";
              animation_duration_open = 400;
              animation_duration_close = 150;
              animation_duration_move = 400;
              animation_duration_tag = 300;
              zoom_initial_ratio = 0.87;

              animation_curve_open = "0.23,1.0,0.32,1";
              animation_curve_move = "0.23,1.0,0.32,1";
              animation_curve_tag = "0.23,1.0,0.32,1";
              animation_curve_close = "0.08,0.92,0,1";
              animation_curve_focus = "0.23,1.0,0.32,1";
              animation_curve_opacity_fade_in = "0.23,1.0,0.32,1";
              animation_curve_opacity_fade_out = "0.5,0.5,0.5,0.5";

              tag_num = 6;
              default_master_factor = 0.55;
              default_master_count = 1;
              center_master_overspread = 1;

              repeat_delay = 300;
              repeat_rate = 25;
              numlock_on = 0;
              sloppy_focus = 0;
              warp_cursor = 0;

              focus_on_activate = 0;

              view_current_to_back = 1;

              xwayland_persistence = 1;

              env = [ "XCURSOR_SIZE,32" ];

              monitor_rule = [
                "model:LG HDR WQHD,width:3440,height:1440,refresh:75.05,x:0,y:0,scale:1"
                "name:.*,width:0,height:0,refresh:0,x:0,y:0,scale:1"
              ];

              tag_rule = [
                "id:1,layout_name:center_tile,monitor_model:LG HDR WQHD"
                "id:2,layout_name:center_tile,monitor_model:LG HDR WQHD"
                "id:3,layout_name:center_tile,monitor_model:LG HDR WQHD"
                "id:4,layout_name:center_tile,monitor_model:LG HDR WQHD"
                "id:5,layout_name:center_tile,monitor_model:LG HDR WQHD"
              ];

              circle_layout = "tile,center_tile,monocle";

              scratchpad_width_ratio = 0.7;
              scratchpad_height_ratio = 0.7;

              window_rule = [
                "is_named_scratchpad:1,app_id:kitty-term,width:0.7,height:0.7"
                "is_named_scratchpad:1,app_id:org.gnome.Nautilus"
                "is_named_scratchpad:1,app_id:bitwarden"
                "is_named_scratchpad:1,app_id:Slack"
                "is_named_scratchpad:1,app_id:io.ente.auth"
              ];

              bind =
                sharedBinds
                ++ workspaceBinds
                ++ [
                  "SUPER,slash,spawn,dms ipc call keybinds toggle mangowc # Keybind cheatsheet"

                  "SUPER,c,killclient # Close window"
                  "SUPER,f,togglefullscreen # Fullscreen"
                  "SUPER+SHIFT,f,togglefloating # Toggle floating"
                  "SUPER,x,focuslast # Focus last window"
                  "SUPER,o,switch_layout # Cycle layout"

                  "SUPER,Return,zoom # Swap with master"
                  "SUPER+ALT,i,incnmaster,+1 # Add master"
                  "SUPER+ALT,d,incnmaster,-1 # Remove master"

                  "SUPER,h,focusdir,left # Focus left"
                  "SUPER,l,focusdir,right # Focus right"
                  "SUPER,k,focusdir,up # Focus up"
                  "SUPER,j,focusdir,down # Focus down"

                  "SUPER+SHIFT,h,exchange_client,left # Move window left"
                  "SUPER+SHIFT,l,exchange_client,right # Move window right"
                  "SUPER+SHIFT,k,exchange_client,up # Move window up"
                  "SUPER+SHIFT,j,exchange_client,down # Move window down"

                  "SUPER+CTRL,l,setmfact,+0.02 # Grow master"
                  "SUPER+CTRL,h,setmfact,-0.02 # Shrink master"

                  "SUPER,z,spawn,${viewPrevTag} # Previous workspace"

                  "SUPER,grave,toggle_named_scratchpad,kitty-term,none,kitty --class kitty-term # Scratchpad: terminal"
                  "SUPER,t,toggle_named_scratchpad,org.gnome.Nautilus,none,nautilus # Scratchpad: files"
                  "SUPER+SHIFT,o,toggle_named_scratchpad,bitwarden,none,bitwarden # Scratchpad: Bitwarden"
                  "SUPER+SHIFT,s,toggle_named_scratchpad,Slack,none,slack # Scratchpad: Slack"
                  "SUPER+SHIFT,e,toggle_named_scratchpad,io.ente.auth,none,enteauth # Scratchpad: Ente Auth"

                  "SUPER,n,spawn,${stashToggle} # Stash / unstash window"
                  "SUPER+SHIFT,n,view,6 # Show stash"
                  "SUPER+SHIFT,u,spawn,${restoreToOrigin} # Restore window to origin"

                  "ALT,Tab,focusstack,next # Cycle windows"

                  "SUPER,p,spawn,${screenshotFull} # Screenshot: full screen"
                  "SUPER+CTRL,p,spawn,${screenshotArea} # Screenshot: area"
                  "SUPER+ALT,p,spawn,${screenshotAnnotate} # Screenshot: annotate area"

                  "SUPER+SHIFT,c,reload_config # Reload config"
                  "SUPER+SHIFT,q,quit # Quit session"
                ];

              mousebind = [
                "SUPER,btn_left,moveresize,move # Drag window"
                "SUPER,btn_right,moveresize,resize # Resize window"
              ];
            };
          };
        };
    };
  };
}
