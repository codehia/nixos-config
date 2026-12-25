{ den, inputs, ... }:
let
  baseSettings = builtins.fromJSON (builtins.readFile ./dms-settings.json);

  # Hide mango tag 6 unless it's active.
  dmsShellDir =
    pkgs: pkg:
    pkgs.runCommand "dms-shell-dir-${pkg.version}" { } ''
      cp -rL ${pkg.src}/quickshell $out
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
      isLaptop = host.hasAspect den.aspects.laptop;
      patchBarConfig =
        bar:
        lib.recursiveUpdate bar {
          rightWidgets = builtins.filter (widget: isLaptop || widget.id != "battery") bar.rightWidgets;
        };
      settings = lib.recursiveUpdate baseSettings {
        barConfigs = map patchBarConfig baseSettings.barConfigs;
      };

      monitorFolders = {
        "LG HDR WQHD" = "ultrawide";
        "eDP-1" = "regular";
      };
      folderPath = folder: "${inputs.wallpapers}/${folder}";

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

      dmsCfg = osConfig.programs.dank-material-shell;
    in
    {
      imports = [ inputs.dms.homeModules.dank-material-shell ];

      xdg = {
        stateFile."dms/session.json" = {
          target = "dms/session.nix.json";
          onChange = ''install -m644 "${config.xdg.stateHome}/dms/session.nix.json" "${config.xdg.stateHome}/dms/session.json"'';
        };
        configFile = {
          "dms/plugins/dankPomodoroTimer".force = true;
          # Skip the What's New popup.
          "dms/.changelog-${lib.versions.majorMinor dmsCfg.package.version}".text = "";
        };
      };

      programs.dank-material-shell = {
        enable = true;
        inherit (dmsCfg) package;
        enableSystemMonitoring = true;
        enableVPN = true;
        enableDynamicTheming = false;
        enableAudioWavelength = false;
        enableCalendarEvents = false;
        inherit settings;
        session = {
          perMonitorWallpaper = true;
          monitorWallpapers = lib.mapAttrs (_monitor: firstWallpaper) monitorFolders;
          monitorCyclingSettings = lib.mapAttrs (_monitor: cyclingSettings) monitorFolders;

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
          dayAgenda.src = ./day-agenda;
          dankPomodoroTimer.src =
            pkgs.fetchFromGitHub {
              owner = "AvengeMedia";
              repo = "dms-plugins";
              rev = "141841fc85e01494df6d217bd5a27c65da87256d";
              hash = "sha256-/155wFIotV9xiZzX9XRGs3ANjBcLJwS4kNDDNO6WkF0=";
            }
            + "/DankPomodoroTimer";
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
          dankNotepadModule.src =
            pkgs.fetchFromGitHub {
              owner = "duxlabs-dev";
              repo = "dux-plugins";
              rev = "a486ffcf15f81d578710fae31d6129b3a210d3f5";
              hash = "sha256-9JQCQBKdGr+t1lzYttda/NUXdyGA2oq7CSE/3nHkWdE=";
            }
            + "/DankNotepadModule";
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
        Service.Environment = [
          # The kvantum Qt theme freezes DMS.
          "QT_QPA_PLATFORMTHEME=gtk3"
          "DMS_DISABLE_MATUGEN=1"
          "DMS_SHELL_DIR=${dmsShellDir pkgs.unstable dmsCfg.package}"
        ];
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

      nixos = { host, pkgs, ... }: {
        imports = [
          inputs.dms.nixosModules.dank-material-shell
          inputs.dank-greeter.nixosModules.default
        ];
        programs = {

          dms-greeter = {
            enable = true;
            compositor = {
              name = "mango";
              customConfig = ''
                # dms-greeter mango config
              '';
            };
            configHome = "/home/${host.settings.greetd.user}";
          };
          dank-material-shell = {
            enable = true;
            package = pkgs.dux-shell;
            enableCalendarEvents = false;
          };
          dux-calendar = {
            enable = true;
            package = pkgs.dux-calendar;
            systemd.enable = true;
          };
          dux-search = {
            enable = true;
            package = pkgs.dux-search;
          };
        };
        systemd = {
          user.services.dcal.environment.DANKCAL_NO_TRAY = "1";
        };
        # Conflicts with TLP.
        services.power-profiles-daemon.enable = false;
      };

      homeManager = dmsHome;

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

        homeManager = { pkgs, ... }: {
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
