#!/usr/bin/env bash
# Shared palette (0xAARRGGBB), taken from kitty's Base2Tone Lavender Dark theme.
# Sourced by sketchybarrc, plugins and ~/.config/borders/bordersrc.

# Island glass effect (kitty-like): background alpha + blur.
# Alpha byte: ff = solid, d9 = 85% (kitty), a6 = 65%, 80 = 50%. Blur: 0 = off.
export BAR_ALPHA=a6
export BAR_BLUR=20
export BAR_BG=0x${BAR_ALPHA}201d2a   # island background (kitty background colour)
export SURFACE=0x664b455f     # unfocused workspace pill
# Accent for dark/red wallpapers: soft mint green (red's complement, but not neon).
export ACCENT=0xe674d7a0      # focused workspace pill (90% opaque)
export BORDER_ACTIVE=0xe674d7a0 # active window border (90% opaque)
export ON_ACCENT=0xff201d2a   # text drawn on top of ACCENT
export TEXT=0xfffaf8fc        # normal text
export TEXT_DIM=0xffb2a4bc    # secondary text
export AMBER=0xffffb454       # warning (battery < 30%)
export RED=0xffff5c7a         # critical (battery < 20%)
export BADGE=$AMBER           # service-mode badge (amber stays visible on red wallpapers)
export BORDER_INACTIVE=0x334b455f

# Wallpaper-derived accent (written by ~/dotfiles/wall/wall); overrides ACCENT/BORDER_ACTIVE above.
[ -f "$HOME/.cache/wallaccent/accent.sh" ] && source "$HOME/.cache/wallaccent/accent.sh"
