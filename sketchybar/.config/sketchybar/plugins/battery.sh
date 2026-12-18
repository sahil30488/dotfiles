#!/usr/bin/env bash
# Battery level, charging state and low-battery colours. One pmset call.
# pmset line looks like: "-InternalBattery-0 (id=...)	80%; AC attached; not charging present: true"

source "$CONFIG_DIR/colors.sh"

BATT="$(pmset -g batt)"
PERCENTAGE="$(echo "$BATT" | grep -Eo '[0-9]+%' | head -1 | tr -d '%')"
[ -z "$PERCENTAGE" ] && exit 0   # no battery (desktop Mac)

case "$PERCENTAGE" in
  9[0-9] | 100) ICON=$'\xef\x89\x80' ;;   # full
  [6-8][0-9])   ICON=$'\xef\x89\x81' ;;   # three quarters
  [3-5][0-9])   ICON=$'\xef\x89\x82' ;;   # half
  [1-2][0-9])   ICON=$'\xef\x89\x83' ;;   # quarter
  *)            ICON=$'\xef\x89\x84' ;;   # empty
esac

# "charging" / "finishing charge" = actually charging; "AC attached; not charging" = plugged in only
case "$BATT" in
  *"; charging"* | *"finishing charge"*) ICON=$'\xef\x83\xa7' ;;   # bolt
  *"AC attached"*)                        ICON=$'\xef\x87\xa6' ;;   # plug
esac

if   [ "$PERCENTAGE" -lt 20 ]; then COLOR=$RED
elif [ "$PERCENTAGE" -lt 30 ]; then COLOR=$AMBER
else                                COLOR=$TEXT
fi

sketchybar --set "$NAME" icon="$ICON" label="${PERCENTAGE}%" icon.color=$COLOR label.color=$COLOR
