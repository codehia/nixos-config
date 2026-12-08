# shellcheck shell=bash
# Battery charge mode; current one highlighted. `tlp setcharge` alone re-applies tlp.nix's thresholds.
active=1
[ "$(cat /sys/class/power_supply/BAT0/charge_control_end_threshold)" -lt 100 ] && active=0

pick=$(printf 'Health mode\nFull charge\n' | dms dmenu -p "Battery" --icon battery \
  --no-custom -a "$active") || exit 0
case "$pick" in
  "Health mode") sudo tlp setcharge ;;
  "Full charge") sudo tlp fullcharge ;;
  *) exit 0 ;;
esac
notify-send -a Battery "Battery" "$pick"
