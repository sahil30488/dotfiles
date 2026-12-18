#!/usr/bin/env bash
# Shows the focused app's icon (sketchybar-app-font) and name.
# front_app_switched passes the app name in $INFO.

if [ "$SENDER" = "front_app_switched" ]; then
  source "$CONFIG_DIR/helpers/icon_map.sh"
  __icon_map "$INFO"
  sketchybar --set "$NAME" icon="$icon_result" label="$INFO"
fi
