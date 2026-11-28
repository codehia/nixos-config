# shellcheck shell=bash
# Running sessions. Enter attaches (a new name creates one), Ctrl+R renames,
# Ctrl+D kills. `dms dmenu --keybind N=…` exits 9+N when accepted that way.
attach() { setsid -f ghostty -e tmux new-session -A -s "$1"; }

sessions=$(tmux list-sessions -F '#S' 2>/dev/null || true)
if [ -z "$sessions" ]; then
  name=$(dms dmenu --prompt-only -p tmux --icon terminal --placeholder "New session name") || exit 0
  [ -z "$name" ] || attach "$name"
  exit 0
fi

rc=0
name=$(printf '%s\n' "$sessions" | dms dmenu -p tmux --icon terminal \
  --placeholder "Session (new name creates one)" \
  --mesg "Enter attach · Ctrl+R rename · Ctrl+D kill" \
  --keybind 1=ctrl+r --keybind 2=ctrl+d) || rc=$?
[ -n "$name" ] || exit 0

case $rc in
0) attach "$name" ;;
10)
  new=$(dms dmenu --prompt-only -p "Rename $name" --icon edit --placeholder "$name") || exit 0
  [ -z "$new" ] || tmux rename-session -t "=$name" "$new"
  ;;
11) tmux kill-session -t "=$name" ;;
esac
