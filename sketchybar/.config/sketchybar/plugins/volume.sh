#!/usr/bin/env bash
# Volume item. Click = mute/unmute, scroll = change volume.
# volume_change passes the new volume in $INFO; other senders read it from macOS.

current_volume() { osascript -e 'output volume of (get volume settings)' 2>/dev/null; }
is_muted()       { [ "$(osascript -e 'output muted of (get volume settings)' 2>/dev/null)" = "true" ]; }

case "$SENDER" in
  mouse.clicked)
    osascript -e 'set volume output muted (not (output muted of (get volume settings)))'
    ;;
  mouse.scrolled)
    VOL="$(current_volume)"
    case "$VOL" in '' | *[!0-9]*) exit 0 ;; esac   # output without volume control (e.g. HDMI)
    NEW=$(( VOL + SCROLL_DELTA * 2 ))
    [ "$NEW" -lt 0 ] && NEW=0
    [ "$NEW" -gt 100 ] && NEW=100
    osascript -e "set volume output volume $NEW"
    exit 0   # macOS then fires volume_change, which redraws this item
    ;;
esac

if [ "$SENDER" = "volume_change" ]; then VOLUME="$INFO"; else VOLUME="$(current_volume)"; fi

if is_muted; then
  sketchybar --set "$NAME" icon=$'\xf3\xb0\x96\x81' label="muted"
  exit 0
fi

case "$VOLUME" in
  '' | *[!0-9]*)        ICON=$'\xf3\xb0\x95\xbe'; LABEL="--" ;;   # unknown (no volume control)
  [6-9][0-9] | 100)     ICON=$'\xf3\xb0\x95\xbe'; LABEL="$VOLUME%" ;;
  [3-5][0-9])           ICON=$'\xf3\xb0\x96\x80'; LABEL="$VOLUME%" ;;
  [1-9] | [1-2][0-9])   ICON=$'\xf3\xb0\x95\xbf'; LABEL="$VOLUME%" ;;
  *)                    ICON=$'\xf3\xb0\x96\x81'; LABEL="$VOLUME%" ;;
esac

sketchybar --set "$NAME" icon="$ICON" label="$LABEL"
