# DankMaterialShell.
#   den.aspects.dms      — NixOS module: system services + nixpkgs-unstable dux-shell. Host includes.
#   den.aspects.dms-home — per-user HM config; laptop bits when the host has den.aspects.laptop. User includes.
# HM reuses the NixOS package via osConfig, and the HM dms service loads the patched QML (dmsShellDir).
{
  den,
  inputs,
  lib,
  ...
}:
let
  # dms-settings.json has runningAppsCurrentWorkspace = false.
  # Hyprland special workspaces (scratchpads) have negative workspace IDs, so they
  # never match the current regular workspace and would be permanently hidden from the running
  # apps list if this were true.
  baseSettings = builtins.fromJSON (builtins.readFile ./dms-settings.json);

  # Hide the mango stash tag (tag 6, "S") from the bar unless it is the
  # active tag. DMS has no per-tag filter — with dwlShowAllTags the
  # switcher renders every tag, so patch the mango branch of
  # WorkspaceModel.js. DMS tags are 0-based (MangoService maps index-1),
  # so the stash is tag.tag === 5; state === 1 means active.
  # --replace-fail makes a DMS update that restructures this line fail
  # the build instead of silently regressing.
  # The nixpkgs package embeds its QML in the binary, so patching it would
  # recompile DMS. Instead: patched copy of the package's own QML, loaded via
  # DMS_SHELL_DIR (upstream's customization hook). PAM edits mirror nixpkgs' preBuild.
  dmsShellDir =
    pkgs: pkg:
    pkgs.runCommand "dms-shell-dir-${pkg.version}" { } ''
      cp -rL ${pkg.src}/quickshell $out # -L: DCommon is a relative symlink into the source tree
      chmod -R u+w $out
      substituteInPlace $out/Common/WorkspaceModel.js \
        --replace-fail 'return tags.map(tag => mangoRecord(tag.tag, tag, screenName));' \
                       'return tags.filter(tag => tag.tag !== 5 || tag.state === 1).map(tag => mangoRecord(tag.tag, tag, screenName));'
      substituteInPlace $out/assets/pam/fprint \
        --replace-fail pam_fprintd.so ${pkgs.fprintd}/lib/security/pam_fprintd.so \
        --replace-fail pam_deny.so ${pkgs.pam}/lib/security/pam_deny.so \
        --replace-fail pam_permit.so ${pkgs.pam}/lib/security/pam_permit.so
      substituteInPlace $out/assets/pam/u2f \
        --replace-fail pam_u2f.so ${pkgs.pam_u2f}/lib/security/pam_u2f.so \
        --replace-fail pam_deny.so ${pkgs.pam}/lib/security/pam_deny.so \
        --replace-fail pam_permit.so ${pkgs.pam}/lib/security/pam_permit.so
      substituteInPlace $out/assets/pam/other \
        --replace-fail pam_deny.so ${pkgs.pam}/lib/security/pam_deny.so
    '';

  # dms-home's home-manager module. `host` comes from den's class-module injection.
  dmsHome =
    {
      host,
      pkgs,
      lib,
      config,
      osConfig,
      ...
    }:
    let
      # True on hosts that include the laptop aspect. The laptop aspect has nixos
      # content, so the class-module host.hasAspect sees it. Read lazily, inside
      # module values only — hasAspect must never decide includes.
      isLaptop = host.hasAspect den.aspects.laptop;
      patchBarConfig =
        bar:
        lib.recursiveUpdate bar {
          rightWidgets = builtins.filter (
            w:
            let
              id = if builtins.isAttrs w then w.id else w;
            in
            isLaptop || id != "battery"
          ) bar.rightWidgets;
        };
      settings = lib.recursiveUpdate baseSettings {
        showBattery = isLaptop;
        osdPowerProfileEnabled = false;
        barConfigs = map patchBarConfig baseSettings.barConfigs;

        # Disable matugen — not installed (enableDynamicTheming = false).
        # runDmsMatugenTemplates must be TRUE, counterintuitively: it only picks
        # which skip list Theme.qml builds, and its false-branch hardcoded list
        # omits mangowc/hyprland — so those templates still rendered on every
        # wallpaper change, rewriting ~/.config/mango/dms/colors.conf, which
        # MangoService watches → reload_config + "mango: config reloaded" toast.
        # With true, the per-template flags below apply and cover all templates.
        runUserMatugenTemplates = false;
        runDmsMatugenTemplates = true;
        matugenTemplateGtk = false;
        matugenTemplateNiri = false;
        matugenTemplateHyprland = false;
        matugenTemplateMangowc = false;
        matugenTemplateQt5ct = false;
        matugenTemplateQt6ct = false;
        matugenTemplateFirefox = false;
        matugenTemplatePywalfox = false;
        matugenTemplateZenBrowser = false;
        matugenTemplateVesktop = false;
        matugenTemplateVencord = false;
        matugenTemplateEquibop = false;
        matugenTemplateGhostty = false;
        matugenTemplateKitty = false;
        matugenTemplateFoot = false;
        matugenTemplateAlacritty = false;
        matugenTemplateNeovim = false;
        matugenTemplateWezterm = false;
        matugenTemplateDgop = false;
        matugenTemplateKcolorscheme = false;
        matugenTemplateVscode = false;
        matugenTemplateEmacs = false;
        matugenTemplateZed = false;

        # Disable audio visualizer — cava not installed (enableAudioWavelength = false).
        audioVisualizerEnabled = false;

        # Disable media playback OSD — DMS fires it on every MPRIS MetadataChanged signal,
        # which streaming apps (e.g. Helium) emit every second. No config option to limit
        # it to play/pause/track changes only; upstream fix needed in MediaPlaybackOSD.qml.
        osdMediaPlaybackEnabled = false;

        # Dash media card: Bento style squeezes the title font (wdth 25, DashMetrics.qml);
        # Material uses the normal font.
        dashOptions.media.playerStyle = "material";

        # Dash overview (6-column grid), as set by hand in the DMS GUI (2026-11-19).
        dashCards = [
          {
            id = "clock";
            w = 3;
            h = 1;
            col = 0;
            row = 0;
          }
          {
            id = "weather";
            w = 3;
            h = 1;
            col = 0;
            row = 1;
          }
          {
            id = "plugin_dayAgenda";
            w = 3;
            h = 3;
            col = 3;
            row = 3;
          }
          {
            id = "calendar";
            w = 3;
            h = 3;
            col = 0;
            row = 2;
          }
          {
            id = "media";
            w = 3;
            h = 1;
            col = 0;
            row = 5;
          }
          {
            id = "notifications";
            w = 3;
            h = 3;
            col = 3;
            row = 0;
          }
        ];

        # Dash tabs: only Overview and Digital wellbeing.
        dashTabs = [
          {
            id = "overview";
            enabled = true;
          }
          {
            id = "media";
            enabled = false;
          }
          {
            id = "wallpaper";
            enabled = false;
          }
          {
            id = "weather";
            enabled = false;
          }
          {
            id = "wellbeing";
            enabled = true;
          }
          {
            id = "notifications";
            enabled = false;
          }
          {
            id = "settings";
            enabled = false;
          }
        ];

        # Lock session before suspend/hibernate.
        lockBeforeSuspend = true;
      };
      home = config.home.homeDirectory;

      # Detects max connected-display width via kernel DRM sysfs (no Wayland or DMS required),
      # populates ~/Pictures/Wallpapers/active/ with symlinks from the right resolution folder.
      # Idempotent — safe to re-trigger on display hotplug (e.g. from Kanshi).
      # Tools the script needs; shared by the service and the activation below.
      wallpaperSelectPath = lib.makeBinPath [
        pkgs.gawk
        pkgs.findutils
        pkgs.coreutils
      ];

      wallpaperSelectScript = pkgs.writeShellScript "dms-wallpaper-select" ''
        WALLPAPER_BASE="$HOME/Pictures/Wallpapers"
        ACTIVE_DIR="$WALLPAPER_BASE/active"

        # Widest single connected display (kernel DRM sysfs, not combined)
        WIDTH=$(
          for d in /sys/class/drm/card*-*/; do
            [ "$(cat "$d/status" 2>/dev/null)" = "connected" ] && cat "$d/modes" 2>/dev/null
          done | awk -Fx '{print $1}' | sort -n | tail -1
        )

        if [ "''${WIDTH:-0}" -ge 3440 ]; then
          FOLDER="$WALLPAPER_BASE/ultrawide"
        else
          FOLDER="$WALLPAPER_BASE/regular"
        fi

        # Ensure Wallpapers/ is writable (rsync from nix store can leave it 555)
        chmod u+w "$WALLPAPER_BASE" 2>/dev/null || true

        mkdir -p "$ACTIVE_DIR"
        find "$ACTIVE_DIR" -maxdepth 1 -type l -delete

        for f in "$FOLDER"/*; do
          [ -f "$f" ] || continue
          ln -sf "$f" "$ACTIVE_DIR/$(basename "$f")"
        done

        # Extension-less link as initial wallpaper — excluded from cycling by find's -iname patterns
        FIRST=$(ls "$FOLDER" 2>/dev/null | head -1)
        [ -n "$FIRST" ] && ln -sf "$FOLDER/$FIRST" "$ACTIVE_DIR/wallpaper" || true
      '';

      wallpaperSelectService = {
        Unit = {
          Description = "Select wallpaper folder based on monitor resolution";
          After = [ "graphical-session.target" ];
          PartOf = [ "graphical-session.target" ];
        };
        Service = {
          Type = "oneshot";
          ExecStart = "${wallpaperSelectScript}";
          RemainAfterExit = true;
          Environment = "PATH=/run/current-system/sw/bin:${wallpaperSelectPath}";
        };
        Install.WantedBy = [ "graphical-session.target" ];
      };

      # Same package the NixOS module installs (nixpkgs-unstable dux-shell).
      dmsCfg = osConfig.programs.dank-material-shell;

      finalSettings = lib.recursiveUpdate settings {
        customThemeFile = "${home}/.config/dms/themes/catppuccin/theme.json";
        currentThemeName = "custom"; # DMS Theme.qml only loads customThemeFile when name === "custom"
        currentThemeCategory = "custom";
      };
    in
    {
      imports = [ inputs.dms.homeModules.dank-material-shell ];

      home = {
        file.".config/dms/themes/catppuccin/theme.json".source = ./catppuccin-theme.json;

        # Sync wallpapers from config repo to ~/Pictures/Wallpapers.
        activation.syncWallpapers = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
          wallpaperSrc="${inputs.wallpapers}"
          wallpaperDst="$HOME/Pictures/Wallpapers"

          if [ -d "$wallpaperSrc" ] && [ -n "$(ls -A "$wallpaperSrc" 2>/dev/null)" ]; then
            $DRY_RUN_CMD mkdir -p "$wallpaperDst"
            $DRY_RUN_CMD chmod u+w "$wallpaperDst"
            $DRY_RUN_CMD ${pkgs.rsync}/bin/rsync -a --checksum --delete --no-perms --chmod=D755,F644 --exclude='active' "$wallpaperSrc/" "$wallpaperDst/"

            # Pre-populate active/ so DMS has a wallpaper even before the service runs.
            PATH="${wallpaperSelectPath}:$PATH" $DRY_RUN_CMD ${wallpaperSelectScript} || true
          fi
        '';
      };

      # HM can only symlink; link the Nix copy beside it and copy it in when it changes.
      xdg.stateFile."dms/session.json" = {
        target = "dms/session.nix.json";
        onChange = ''install -m644 "${config.xdg.stateHome}/dms/session.nix.json" "${config.xdg.stateHome}/dms/session.json"'';
      };

      # force=true replaces the stale real directory (from a pre-nix manual DMS install)
      # with the nix-managed symlink. DMS only reads plugin dirs — state goes to
      # ~/.local/state/dms/plugins/ — so read-only nix store is fine.
      xdg.configFile."dms/plugins/dankPomodoroTimer".force = true;

      # DMS shows "What's New" until ~/.config/dms/.changelog-<major.minor> exists.
      # Pre-create it for the installed version so the popup never appears.
      xdg.configFile."dms/.changelog-${lib.versions.majorMinor dmsCfg.package.version}".text = "";

      programs.dank-material-shell = {
        enable = true;
        inherit (dmsCfg) package;
        enableSystemMonitoring = true;
        enableVPN = true;
        enableDynamicTheming = false;
        enableAudioWavelength = false;
        enableCalendarEvents = false; # no khal; DMS uses dcal (dms nixos block)
        settings = finalSettings;
        session = {
          wallpaperPath = "${home}/Pictures/Wallpapers/active/wallpaper";
          wallpaperCyclingEnabled = true;
          wallpaperCyclingMode = "interval";
          wallpaperCyclingInterval = 300;

          # Night light: warm amber after 18:00, neutral during the day.
          # DMS's built-in wlr-gamma-control-v1 — one implementation for every
          # compositor (hyprsunset was removed in favor of this).
          nightModeEnabled = true;
          nightModeAutoEnabled = true;
          nightModeAutoMode = "time";
          nightModeTemperature = 3000;
          nightModeHighTemperature = 6500;
          nightModeStartHour = 18;
          nightModeStartMinute = 0;
          nightModeEndHour = 6;
          nightModeEndMinute = 0;
        };
        plugins = {
          dayAgenda.src = ./day-agenda; # local dash card: today's events
          dankPomodoroTimer.src =
            pkgs.fetchFromGitHub {
              owner = "AvengeMedia";
              repo = "dms-plugins";
              rev = "141841fc85e01494df6d217bd5a27c65da87256d";
              hash = "sha256-/155wFIotV9xiZzX9XRGs3ANjBcLJwS4kNDDNO6WkF0=";
            }
            + "/DankPomodoroTimer";
          # `=` trigger. qalc by store path (not PATH) for unit + currency conversion;
          # exchange rates refresh at most daily.
          calculator = {
            src = pkgs.fetchFromGitHub {
              owner = "rochacbruno";
              repo = "DankCalculator";
              rev = "a27b80ad8c3dd42da11af83461674fb362817515";
              hash = "sha256-fw5ySERKzK4iSzZhneIp06zFCP1FnxscbI/COzmPAGQ=";
            };
            settings = {
              calcEngine = "qalc";
              qalcCommand = ''${pkgs.libqalculate}/bin/qalc -i -t -set "decimal comma off" -set "update exchange rates 1" -c 0'';
            };
          };
          # Markdown preview + syntax highlighting in the DMS notepad (renders via `dms chroma`).
          dankNotepadModule.src =
            pkgs.fetchFromGitHub {
              owner = "duxlabs-dev";
              repo = "dux-plugins";
              rev = "a486ffcf15f81d578710fae31d6129b3a210d3f5";
              hash = "sha256-9JQCQBKdGr+t1lzYttda/NUXdyGA2oq7CSE/3nHkWdE=";
            }
            + "/DankNotepadModule";
          # `@` trigger; opens results via xdg-open.
          webSearch.src = pkgs.fetchFromGitHub {
            owner = "devnullvoid";
            repo = "dms-web-search";
            rev = "821f5b437ea96739ce1cbc85ce324fb55e8884bb";
            hash = "sha256-UqFgAjW2A75dtlvOZkq4Vv/v/DROoc/ouCXBaVlksPI=";
          };
        };
        managePluginSettings = true;
        systemd = {
          enable = true;
          restartIfChanged = true;
        };
      };

      systemd.user.services.dms-wallpaper-select = wallpaperSelectService;

      systemd.user.services.dms = {
        # qt5ct/qt6ct config requests kvantum as the Qt style, but kvantum fails
        # to load due to a qtsvg version mismatch, causing quickshell to deadlock.
        # Bypass qt5ct entirely for DMS — it uses its own QML theme anyway.
        Service.Environment = [
          "QT_QPA_PLATFORMTHEME=gtk3"
          "DMS_SHELL_DIR=${dmsShellDir pkgs.unstable dmsCfg.package}" # unstable: same fprintd/pam as dux-shell
        ];
        # UWSM owns the session (hyprland.systemd.enable = false), so hyprland-session.target
        # is never created. Override to graphical-session.target which UWSM activates instead.
        Install.WantedBy = lib.mkForce [ "graphical-session.target" ];
        # Wait for wallpaper selection before starting.
        Unit.After = [ "dms-wallpaper-select.service" ];
        Unit.Wants = [ "dms-wallpaper-select.service" ];
      };
    };
in
{
  flake-file.inputs = {
    wallpapers = {
      url = "git+https://codeberg.org/codehia/wallpapers";
      flake = false;
    };
    dms = {
      # Modules only (the package comes from nixpkgs-unstable). `stable` = latest release, not master/beta.
      url = "github:duxlabs-dev/dux-shell/stable";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    dank-greeter = {
      url = "github:duxlabs-dev/dux-greeter";
      inputs.nixpkgs.follows = "nixpkgs-unstable";
    };
  };

  den.aspects = {
    dms = {
      settings.greeterWallpaper = lib.mkOption {
        type = lib.types.str;
        default = "ultrawide/7645o6b2nno81.png";
        description = "Greeter wallpaper, relative to the wallpapers input; match the host's display shape.";
      };

      # Every user of a host with DMS gets the home half; it reads the
      # programs.dank-material-shell option this aspect's nixos half declares.
      nixos =
        {
          config,
          host,
          pkgs,
          ...
        }:
        {
          imports = [
            inputs.dms.nixosModules.dank-material-shell
            inputs.dank-greeter.nixosModules.default
          ];
          programs = {

            # Replaces tuigreet as greetd's default_session; greetd.nix keeps initial_session.
            dms-greeter = {
              enable = true;
              compositor = {
                name = "mango";
                # mango needs a config file: without -C it looks in ~/.config/mango (greeter HOME
                # is /var/empty) then /etc/mango (absent on NixOS). Upstream's baseline is a comment.
                customConfig = ''
                  # dms-greeter mango config
                '';
              };
              configHome = "/home/${config.services.greetd.settings.initial_session.user}";
            };
            # Fixed greeter wallpaper: the user's session.json is a writable copy (HM onChange), so
            # cycling rewrites wallpaperPath and upstream's preStart copy would pick whichever is current.
            # mkAfter: runs after upstream's copy, inside /var/lib/dms-greeter.
            dank-material-shell = {
              enable = true;
              package = pkgs.dux-shell; # Hydra-cached; patch applied via DMS_SHELL_DIR
              enableCalendarEvents = false; # defaults on and installs khal; DMS uses dcal
            };
            # Calendar backend for DMS (replaces khal). Unit ships in the package.
            dux-calendar = {
              enable = true;
              package = pkgs.dux-calendar;
              systemd.enable = true;
            };
            # File/folder index for the DMS launcher (DSearchService).
            dux-search = {
              enable = true;
              package = pkgs.dux-search;
            };
          };
          systemd = {
            services.greetd.preStart = lib.mkAfter ''
              cp -f ${inputs.wallpapers}/${host.settings.dms.greeterWallpaper} wallpaper
            '';
            user.services.dcal.environment.DANKCAL_NO_TRAY = "1"; # no tray icon; reopen with `dcal show`
          };
          # DMS enables power-profiles-daemon by default, which conflicts with TLP.
          services.power-profiles-daemon.enable = false;
        };
    };

    dms-home = {
      homeManager = dmsHome;

      # Laptop-only DMS bits. Delivered to every user on hosts with both dms and
      # laptop (policy.when in den.schema.user.includes below).
      laptop.homeManager =
        { pkgs, ... }:
        let
          # Same shape as dmenu-menus.nix, but laptop-only (needs BAT0).
          batteryMenu = pkgs.writeShellApplication {
            name = "menu-battery";
            runtimeInputs = with pkgs; [
              coreutils
              libnotify
            ];
            text = builtins.readFile ./menus/battery.sh;
          };
        in
        {
          home.packages = [ batteryMenu ];
          xdg.desktopEntries.menu-battery = {
            name = "Battery";
            comment = "Health mode or full charge";
            icon = "battery";
            exec = "menu-battery";
            terminal = false;
          };

          programs.dank-material-shell.plugins.dankBatteryAlerts = {
            src =
              pkgs.fetchFromGitHub {
                owner = "AvengeMedia";
                repo = "dms-plugins";
                rev = "a759ddfccb021ef7e6824685e7a1c3728170977e";
                hash = "sha256-s6zQvPoTaJYMA8A/vUEgQhTE/VhQJZwcGw1ET6bOYKg=";
              }
              + "/DankBatteryAlerts";
            settings.warningThreshold = 15;
          };
        };
    };
  };

  den.schema.user.includes = [
    (den.lib.policy.when ({ host, ... }: host.hasAspect den.aspects.dms) {
      includes = [ den.aspects.dms-home ];
    })
    (den.lib.policy.when
      ({ host, ... }: host.hasAspect den.aspects.dms && host.hasAspect den.aspects.laptop)
      {
        includes = [ den.aspects.dms-home.laptop ];
      }
    )
  ];
}
