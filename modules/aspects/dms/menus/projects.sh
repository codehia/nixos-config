# shellcheck shell=bash
# ~/workspace/<host>/<owner>/<repo> → ghostty + tmux session named after the repo
# (attached if it already exists) running nvim in the repo.
root="$HOME/workspace"
repo=$(find "$root" -mindepth 3 -maxdepth 3 -type d -not -path '*/.*' -printf '%P\n' |
  sort | dms dmenu -p Projects --icon folder --no-custom) || exit 0
[ -n "$repo" ] || exit 0
name=$(basename "$repo" | tr '.:' '__') # tmux session names can't hold . or :
setsid -f ghostty -e tmux new-session -A -s "$name" -c "$root/$repo" "nvim; exec $SHELL"
