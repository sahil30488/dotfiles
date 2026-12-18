#!/bin/bash
set -e

DIR="$HOME/Pictures/Screenshots"
mkdir -p "$DIR"

MODE="${1:-area}"
FILE="$DIR/$(date +%Y-%m-%d_%H-%M-%S).png"

case "$MODE" in
    area)
        /usr/sbin/screencapture -i "$FILE"
        ;;
    full)
        /usr/sbin/screencapture "$FILE"
        ;;
    *)
        echo "Usage: screenshot-clipboard [area|full]"
        exit 1
        ;;
esac

if [[ -s "$FILE" ]]; then
    /usr/bin/osascript - "$FILE" <<'APPLESCRIPT'
on run argv
    set imageFile to POSIX file (item 1 of argv)
    set the clipboard to (read imageFile as «class PNGf»)
end run
APPLESCRIPT
fi