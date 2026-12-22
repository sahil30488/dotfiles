#!/usr/bin/env bash
# Updates all workspace items (space.1 .. space.10, space.M) in ONE sketchybar call.
# Triggered by: aerospace_workspace_change (AeroSpace passes FOCUSED_WORKSPACE),
# aerospace_windows_change, front_app_switched, system_woke, display_change, and --update at startup.
# Written for bash 3.2 compatibility (no associative arrays).

source "$CONFIG_DIR/colors.sh"
source "$CONFIG_DIR/helpers/icon_map.sh"

# Event payload when present, otherwise ask AeroSpace (startup / other events).
FOCUSED="${FOCUSED_WORKSPACE:-$(aerospace list-workspaces --focused 2>/dev/null)}"
# AeroSpace not running yet (e.g. bar started first at login): keep the bar as it is.
[ -z "$FOCUSED" ] && exit 0

# Bash 3.2 has no string-keyed arrays, so each workspace name gets a numeric slot.
# Numbered workspaces use their own number; M (music) uses slot 11. Others are skipped.
ws_slot() {
  case "$1" in
    M) slot=11 ;;
    '' | *[!0-9]*) slot= ;;
    *) slot=$1 ;;
  esac
}

# Collect unique app icons per workspace from a single AeroSpace query.
icons=()
while IFS='|' read -r ws app; do
  ws_slot "$ws"
  [ -z "$slot" ] && continue
  __icon_map "$app"
  case " ${icons[$slot]} " in
    *" $icon_result "*) ;;                                  # already listed
    *) icons[$slot]="${icons[$slot]:+${icons[$slot]} }$icon_result" ;;
  esac
done < <(aerospace list-windows --all --format '%{workspace}|%{app-name}' 2>/dev/null)

args=()
for sid in 1 2 3 4 5 6 7 8 9 10 M; do
  ws_slot "$sid"
  label="${icons[$slot]}"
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
