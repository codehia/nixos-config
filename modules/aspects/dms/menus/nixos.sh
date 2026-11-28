# shellcheck shell=bash
# Justfile recipes ($NH_FLAKE/Justfile) → run in ghostty, which stays open after
# the command so the output (and any sudo prompt) is visible.
recipes=(install boot test dry up history clean)
labels=(
  "Switch (build + activate)"
  "Boot (activate on next boot)"
  "Test (activate, no boot entry)"
  "Dry run (show what would change)"
  "Update all inputs + switch"
  "Generations"
  "Clean old generations"
)
pick=$(printf '%s\n' "${labels[@]}" | dms dmenu -p NixOS --icon settings --no-custom --format i) || exit 0
[ -n "$pick" ] || exit 0
cd "${NH_FLAKE:-$HOME/workspace/codeberg.org/codehia/nixos-config}"
setsid -f ghostty --wait-after-command=true -e just "${recipes[$pick]}"
