# shellcheck shell=bash
# Your processes, busiest first → SIGTERM.
# Name from argv[0]: comm is cut to 15 chars and Nix wrappers show as .foo-wrapped.
procs=$(ps -u "$USER" -o pid=,pcpu=,args= --sort=-pcpu | awk '{
  n = $3; sub(/.*\//, "", n); sub(/^\./, "", n); sub(/-wrapped$/, "", n)
  printf "%s\t%s  ·  %s%% CPU  ·  pid %s\n", $1, n, $2, $1
}')
pick=$(cut -f2 <<<"$procs" | dms dmenu -p "Kill process" --icon dangerous --no-custom --format i) || exit 0
[ -n "$pick" ] || exit 0
line=$(sed -n "$((pick + 1))p" <<<"$procs")
if kill "$(cut -f1 <<<"$line")"; then
  notify-send -a "Kill process" "Sent SIGTERM" "$(cut -f2 <<<"$line")"
else
  notify-send -u critical -a "Kill process" "Couldn't kill" "$(cut -f2 <<<"$line")"
fi
