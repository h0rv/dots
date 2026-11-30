#!/usr/bin/env sh
# Shared by the plugins: load the active dots theme colors, Gruvbox fallbacks.
BAR_FG=0xffd4be98 BAR_ACTIVE=0xffd8a657 BAR_MUTED=0xff7c6f64 BAR_CLOCK=0xffddc7a1
THEME_FILE="$HOME/.dots/themes/current/theme.sh"
[ -f "$THEME_FILE" ] && . "$THEME_FILE"
