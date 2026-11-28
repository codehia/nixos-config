# Small pickers built on `dms dmenu` (the DMS launcher fed a list from stdin; the pick
# comes back on stdout). Scripts live in ./menus/<id>.sh; each becomes `menu-<id>` on
# PATH plus a launcher entry (Super+Space → its name). Keys: wayland/_dms-binds.nix.
{
  den.aspects.dms-home.homeManager =
    { lib, pkgs, ... }:
    let
      menus = with pkgs; {
        projects = {
          name = "Projects";
          comment = "Open a repo in tmux + nvim";
          icon = "folder";
          deps = [
            findutils
            util-linux
          ];
        };
        audio = {
          name = "Audio output";
          comment = "Switch the default audio output";
          icon = "audio-speakers";
          deps = [
            pipewire
            wireplumber
            jq
            gnused
            gnugrep
            libnotify
          ];
        };
        tmux = {
          name = "tmux sessions";
          comment = "Attach, create, rename or kill a tmux session";
          icon = "utilities-terminal";
          deps = [ util-linux ];
        };
        nixos = {
          name = "NixOS";
          comment = "Rebuild, update, generations, clean";
          icon = "nix-snowflake";
          deps = [
            just
            util-linux
          ];
        };
        notes = {
          name = "Notes";
          comment = "Today's journal note, older notes, or a new one";
          icon = "accessories-text-editor";
          deps = [
            findutils
            gnused
            gnugrep
          ];
        };
        kill = {
          name = "Kill process";
          comment = "Pick a process and terminate it";
          icon = "process-stop";
          deps = [
            procps
            gawk
            gnused
            libnotify
          ];
        };
      };

      # writeShellApplication: strict mode + shellcheck at build time.
      script =
        id: m:
        pkgs.writeShellApplication {
          name = "menu-${id}";
          runtimeInputs = [ pkgs.coreutils ] ++ m.deps;
          text = builtins.readFile ./menus/${id}.sh;
        };
    in
    {
      home.packages = lib.mapAttrsToList script menus;

      xdg.desktopEntries = lib.mapAttrs' (
        id: m:
        lib.nameValuePair "menu-${id}" {
          inherit (m) name comment icon;
          exec = "menu-${id}";
          terminal = false;
        }
      ) menus;
    };
}
