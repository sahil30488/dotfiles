#!/usr/bin/env bash
# Updates all workspace items (space.1 .. space.10) in ONE sketchybar call.
# Triggered by: aerospace_workspace_change (AeroSpace passes FOCUSED_WORKSPACE),
# aerospace_windows_change, front_app_switched, system_woke, display_change, and --update at startup.
# Written for bash 3.2 compatibility (no associative arrays).

source "$CONFIG_DIR/colors.sh"
source "$CONFIG_DIR/helpers/icon_map.sh"

# Event payload when present, otherwise ask AeroSpace (startup / other events).
FOCUSED="${FOCUSED_WORKSPACE:-$(aerospace list-workspaces --focused 2>/dev/null)}"
# AeroSpace not running yet (e.g. bar started first at login): keep the bar as it is.
[ -z "$FOCUSED" ] && exit 0

# Collect unique app icons per workspace from a single AeroSpace query.
icons=()
while IFS='|' read -r ws app; do
  case "$ws" in '' | *[!0-9]*) continue ;; esac
  __icon_map "$app"
  case " ${icons[$ws]} " in
    *" $icon_result "*) ;;                                  # already listed
    *) icons[$ws]="${icons[$ws]:+${icons[$ws]} }$icon_result" ;;
  esac
done < <(aerospace list-windows --all --format '%{workspace}|%{app-name}' 2>/dev/null)

args=()
for sid in 1 2 3 4 5 6 7 8 9 10; do
  label="${icons[$sid]}"
  if [ "$sid" = "$FOCUSED" ]; then
    args+=(--set space.$sid drawing=on
           background.color=$ACCENT icon.color=$ON_ACCENT label.color=$ON_ACCENT)
  elif [ -n "$label" ]; then
    args+=(--set space.$sid drawing=on
           background.color=$SURFACE icon.color=$TEXT label.color=$TEXT_DIM)
  else
    args+=(--set space.$sid drawing=off)
    continue
  fi
  if [ -n "$label" ]; then
    args+=(label="$label" label.drawing=on)
  else
    args+=(label.drawing=off)
  fi
done

sketchybar "${args[@]}"
