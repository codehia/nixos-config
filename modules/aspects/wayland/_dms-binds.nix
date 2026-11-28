# DMS IPC keybinds shared by every WM (hyprland, mango).
# `_` prefix: not auto-imported; each WM file imports this and maps it to its own
# bind syntax. mods: "none" | "super" | "super+shift". key: lowercase keysym.
# desc: shown in the DMS keybind cheatsheet (mango: trailing `#` comment).
[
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

  # dmenu pickers (dms/dmenu-menus.nix)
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
]
