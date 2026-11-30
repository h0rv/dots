#!/usr/bin/env sh
. "$(dirname "$0")/theme.sh"

sid="${NAME##*.}"
focused="${FOCUSED_WORKSPACE:-}"

if [ -z "$focused" ] && command -v aerospace >/dev/null 2>&1; then
	focused="$(aerospace list-workspaces --focused 2>/dev/null | sed -n '1p')"
fi

if [ "$sid" = "$focused" ]; then
	sketchybar --set "$NAME" label.color=$BAR_ACTIVE
else
	sketchybar --set "$NAME" label.color=$BAR_MUTED
fi
