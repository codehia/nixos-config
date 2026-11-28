# shellcheck shell=bash
# PipeWire sinks, current default highlighted → wpctl set-default.
sinks=$(pw-dump | jq -r '.[] | select(.info.props."media.class" == "Audio/Sink")
  | "\(.id)\t\(.info.props."node.description")"')
[ -n "$sinks" ] || exit 0
default=$(wpctl inspect @DEFAULT_AUDIO_SINK@ | sed -n '1s/^id \([0-9]*\),.*/\1/p')
active=$(cut -f1 <<<"$sinks" | grep -nx "$default" | cut -d: -f1 || true)

pick=$(cut -f2 <<<"$sinks" | dms dmenu -p "Audio output" --icon speaker \
  --no-custom --format i ${active:+-a "$((active - 1))"}) || exit 0
[ -n "$pick" ] || exit 0
line=$(sed -n "$((pick + 1))p" <<<"$sinks")
wpctl set-default "$(cut -f1 <<<"$line")"
notify-send -a Audio "Audio output" "$(cut -f2 <<<"$line")"
