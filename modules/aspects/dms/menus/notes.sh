# shellcheck shell=bash
dir="$HOME/workspace/github.com/codehia/vault/Journal"
mkdir -p "$dir"
today="$(date +%F).md"

older=$(find "$dir" -maxdepth 1 -name '*.md' -printf '%T@ %f\n' | sort -rn | cut -d' ' -f2- |
  grep -vxF "$today" || true)
pick=$(printf '%s\n' "$today" "$older" | sed '/^$/d' | dms dmenu -p Notes --icon edit_note \
  --placeholder "Search, or type a new note name") || exit 0
[ -n "$pick" ] || exit 0
case $pick in *.md) ;; *) pick="$pick.md" ;; esac

touch "$dir/$pick"
dms ipc call notepad openFile "$dir/$pick"
