#!/usr/bin/env bash
# Focus the display showing the Mission Control desktop numbered by $1 (1–9).
# Return success if the desktop is hidden, missing, or already focused.

set -euo pipefail

if [[ $# -ne 1 || $1 != [1-9] ]]; then
	echo "Usage: focus-desktop-display.sh <1-9>" >&2
	exit 2
fi

# Mission Control skips native full-screen Spaces when numbering desktops.
display=$(yabai -m query --spaces index,display,is-native-fullscreen,is-visible,has-focus | jq -r --argjson desktop "$1" '
	map(select(."is-native-fullscreen" | not))
	| sort_by(.index)
	| .[$desktop - 1]
	| select(."is-visible" and (."has-focus" | not))
	| .display
')

if [[ -n "$display" ]]; then
	yabai -m display --focus "$display"
fi
