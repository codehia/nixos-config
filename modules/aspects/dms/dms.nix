# DankMaterialShell.
#   den.aspects.dms        — system services + nixpkgs-unstable dux-shell, and the HM config of every user on the host.
#   den.aspects.dms.laptop — laptop-only bits. Included by den.aspects.laptop.
# HM reuses the NixOS package via osConfig, and the HM dms service loads the patched QML (dmsShellDir).
{ den, inputs, ... }:
let
  # Matugen: runDmsMatugenTemplates must stay true, else its fallback skip list misses mango/hyprland and reloads mango on every wallpaper change.
  baseSettings = builtins.fromJSON (builtins.readFile ./dms-settings.json);

  # Hide mango stash tag 6 (DMS index 5) unless active. nixpkgs bakes DMS's QML into
  # the binary, so DMS_SHELL_DIR loads a patched copy; the copy needs nixpkgs' PAM path fixes.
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

  # The dms aspect's home-manager module. `host` comes from den's class-module injection.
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
      # Lazy, inside values only: hasAspect must never decide includes.
      isLaptop = host.hasAspect den.aspects.laptop;
      patchBarConfig =
        bar:
        lib.recursiveUpdate bar {
          rightWidgets = builtins.filter (widget: isLaptop || widget.id != "battery") bar.rightWidgets;
        };
      settings = lib.recursiveUpdate baseSettings {
        barConfigs = map patchBarConfig baseSettings.barConfigs;
        customThemeFile = "${config.home.homeDirectory}/.config/dms/themes/catppuccin/theme.json";
      };

      # Monitor (model or connector name) -> wallpaper folder in the wallpapers input.
      # DMS matches the connected screen at runtime; entries for absent screens are unused.
      monitorFolders = {
        "LG HDR WQHD" = "ultrawide";
        "eDP-1" = "regular";
      };
      folderPath = folder: "${inputs.wallpapers}/${folder}";

      # DMS only starts cycling a monitor once it shows a wallpaper from its folder,
      # so each monitor starts on that folder's first file (skipping .gitkeep).
      firstWallpaper =
        folder:
        lib.findFirst (file: !lib.hasPrefix "." (baseNameOf file)) null (
          lib.filesystem.listFilesRecursive (folderPath folder)
        );

      cyclingSettings = folder: {
        enabled = true;
        random = true;
        interval = 300;
        folderPath = folderPath folder;
      };

      # Same package the NixOS module installs (nixpkgs-unstable dux-shell).
      dmsCfg = osConfig.programs.dank-material-shell;
    in
    {
      imports = [ inputs.dms.homeModules.dank-material-shell ];

      home.file.".config/dms/themes/catppuccin/theme.json".source = ./catppuccin-theme.json;

      # HM can only symlink; link the Nix copy beside it and copy it in when it changes.
      xdg.stateFile."dms/session.json" = {
        target = "dms/session.nix.json";
        onChange = ''install -m644 "${config.xdg.stateHome}/dms/session.nix.json" "${config.xdg.stateHome}/dms/session.json"'';
      };

      # Replaces a leftover real dir from a pre-nix install.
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
        inherit settings;
        session = {
          perMonitorWallpaper = true;
          monitorWallpapers = lib.mapAttrs (_monitor: firstWallpaper) monitorFolders;
          monitorCyclingSettings = lib.mapAttrs (_monitor: cyclingSettings) monitorFolders;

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

      systemd.user.services.dms = {
        # Bypass qt5ct: its kvantum style deadlocks quickshell (qtsvg mismatch).
        Service.Environment = [
          "QT_QPA_PLATFORMTHEME=gtk3"
          "DMS_SHELL_DIR=${dmsShellDir pkgs.unstable dmsCfg.package}" # unstable: same fprintd/pam as dux-shell
        ];
        # UWSM never creates hyprland-session.target.
        Install.WantedBy = lib.mkForce [ "graphical-session.target" ];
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
      keybinds = [
        {
          mods = "super";
          key = "space";
          cmd = "dms ipc launcher toggle";
          desc = "App launcher";
        }

        # Media / brightness
        {
          mods = "none";
          key = "F1";
          cmd = "dms ipc audio mute";
          desc = "Mute audio";
        }
        {
          mods = "none";
          key = "F2";
          cmd = "dms ipc audio decrement 5";
          desc = "Volume down";
        }
        {
          mods = "none";
          key = "F3";
          cmd = "dms ipc audio increment 5";
          desc = "Volume up";
        }
        {
          mods = "none";
          key = "F4";
          cmd = "dms ipc audio micmute";
          desc = "Mute microphone";
        }
        {
          mods = "none";
          key = "F5";
          cmd = "dms ipc brightness decrement 10 backlight:amdgpu_bl1";
          desc = "Brightness down";
        }
        {
          mods = "none";
          key = "F6";
          cmd = "dms ipc brightness increment 10 backlight:amdgpu_bl1";
          desc = "Brightness up";
        }

        # DMS toggles
        {
          mods = "super+shift";
          key = "p";
          cmd = "dms ipc powermenu toggle";
          desc = "Power menu";
        }
        {
          mods = "super+shift";
          key = "d";
          cmd = "dms ipc notifications toggleDoNotDisturb";
          desc = "Toggle Do Not Disturb";
        }
        {
          mods = "super+shift";
          key = "i";
          cmd = "dms ipc notepad toggle";
          desc = "Notepad";
        }
        {
          mods = "super+shift";
          key = "v";
          cmd = "dms ipc clipboard toggle";
          desc = "Clipboard history";
        }
        {
          mods = "super+shift";
          key = "b";
          cmd = "dms ipc notifications toggle";
          desc = "Notification center";
        }
        {
          mods = "super+shift";
          key = "g";
          cmd = "dms ipc control-center toggle";
          desc = "Control center";
        }
      ];

      nixos =
        {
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
              configHome = "/home/${host.settings.greetd.user}";
            };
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
            user.services.dcal.environment.DANKCAL_NO_TRAY = "1"; # no tray icon; reopen with `dcal show`
          };
          # DMS enables power-profiles-daemon by default, which conflicts with TLP.
          services.power-profiles-daemon.enable = false;
        };

      # Every user of a host with DMS gets the home half; it reads the
      # programs.dank-material-shell option this aspect's nixos half declares.
      homeManager = dmsHome;

      # Laptop-only DMS bits. Included by den.aspects.laptop.
      laptop = {
        menus = [
          {
            id = "battery";
            name = "Battery";
            comment = "Health mode or full charge";
            icon = "battery";
            deps = [ "libnotify" ];
          }
        ];

        homeManager =
          { pkgs, ... }:
          {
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
  };
}
