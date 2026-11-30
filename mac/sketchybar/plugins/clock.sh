#!/usr/bin/env sh
. "$(dirname "$0")/theme.sh"

sketchybar --set "$NAME" label="$(date '+%a %b %-d %H:%M')" label.color=$BAR_CLOCK
