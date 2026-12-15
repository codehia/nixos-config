# Small pickers built on `dms dmenu` (the DMS launcher fed a list from stdin; the pick
# comes back on stdout). Scripts live in ./menus/<id>.sh; each becomes `menu-<id>` on
# PATH plus a launcher entry (Super+Space → its name). Any aspect can add one by
# emitting `menus`.
{ lib, ... }:
{
  den.quirks.menus = {
    description = "dms dmenu pickers";
    type = lib.types.submodule {
      options = {
        id = lib.mkOption { type = lib.types.str; };
        name = lib.mkOption { type = lib.types.str; };
        comment = lib.mkOption { type = lib.types.str; };
        icon = lib.mkOption { type = lib.types.str; };
        # nixpkgs attribute names
        deps = lib.mkOption { type = lib.types.listOf lib.types.str; };
      };
    };
  };

  den.aspects.dms = {
    menus = [
      {
        id = "projects";
        name = "Projects";
        comment = "Open a repo in tmux + nvim";
        icon = "folder";
        deps = [
          "findutils"
          "util-linux"
        ];
      }
      {
        id = "audio";
        name = "Audio output";
        comment = "Switch the default audio output";
        icon = "audio-speakers";
        deps = [
          "pipewire"
          "wireplumber"
          "jq"
          "gnused"
          "gnugrep"
          "libnotify"
        ];
      }
      {
        id = "tmux";
        name = "tmux sessions";
        comment = "Attach, create, rename or kill a tmux session";
        icon = "utilities-terminal";
        deps = [ "util-linux" ];
      }
      {
        id = "nixos";
        name = "NixOS";
        comment = "Rebuild, update, generations, clean";
        icon = "nix-snowflake";
        deps = [
          "just"
          "util-linux"
        ];
      }
      {
        id = "notes";
        name = "Notes";
        comment = "Today's journal note, older notes, or a new one";
        icon = "accessories-text-editor";
        deps = [
          "findutils"
          "gnused"
          "gnugrep"
        ];
      }
      {
        id = "kill";
        name = "Kill process";
        comment = "Pick a process and terminate it";
        icon = "process-stop";
        deps = [
          "procps"
          "gawk"
          "gnused"
          "libnotify"
        ];
      }
    ];

    keybinds = [
      {
        mods = "super";
        key = "d";
        cmd = "menu-projects";
        desc = "Projects";
      }
      {
        mods = "super";
        key = "a";
        cmd = "menu-audio";
        desc = "Audio output";
      }
      {
        mods = "super";
        key = "s";
        cmd = "menu-tmux";
        desc = "tmux sessions";
      }
      {
        mods = "super";
        key = "r";
        cmd = "menu-nixos";
        desc = "NixOS";
      }
      {
        mods = "super";
        key = "Escape";
        cmd = "menu-kill";
        desc = "Kill process";
      }
      {
        mods = "super";
        key = "i";
        cmd = "menu-notes";
        desc = "Notes (today's journal)";
      }
    ];

    homeManager =
      { menus, pkgs, ... }:
      let
        # writeShellApplication: strict mode + shellcheck at build time.
        script =
          m:
          pkgs.writeShellApplication {
            name = "menu-${m.id}";
            runtimeInputs = [ pkgs.coreutils ] ++ map (dep: pkgs.${dep}) m.deps;
            text = builtins.readFile ./menus/${m.id}.sh;
          };
      in
      {
        home.packages = map script menus;

        xdg.desktopEntries = lib.listToAttrs (
          map (
            m:
            lib.nameValuePair "menu-${m.id}" {
              inherit (m) name comment icon;
              exec = "menu-${m.id}";
              terminal = false;
            }
          ) menus
        );
      };
  };
}
