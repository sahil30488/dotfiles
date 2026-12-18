#!/usr/bin/env bash
# Shows a badge while AeroSpace is in a non-main binding mode (e.g. "service").
# Triggered by AeroSpace's on-mode-changed callback.

MODE="$(aerospace list-modes --current 2>/dev/null)"

if [ -z "$MODE" ] || [ "$MODE" = "main" ]; then
  sketchybar --set "$NAME" drawing=off
else
  sketchybar --set "$NAME" drawing=on label="$(echo "$MODE" | tr '[:lower:]' '[:upper:]')"
fi
