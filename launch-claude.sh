#!/bin/sh
# Open a new tab running Claude Code directly via the plugin pane entrypoint
# (no shell prompt, no visible `claude` command being typed). The tab opens
# in the focused workspace and inherits the focused pane's directory.
HERDR="${HERDR_BIN_PATH:-herdr}"
JQ="$(command -v jq || echo /usr/bin/jq)"

focused=$("$HERDR" pane list 2>/dev/null \
    | "$JQ" -r '[.result.panes[] | select(.focused)][0] // empty
                | "\(.workspace_id)\t\(.foreground_cwd // .cwd // "")"')
ws=${focused%%	*}
dir=${focused#*	}

set -- plugin pane open --plugin claude-launcher --entrypoint claude --placement tab --focus
[ -n "$ws" ] && set -- "$@" --workspace "$ws"
[ -n "$dir" ] && [ -d "$dir" ] && set -- "$@" --cwd "$dir"

exec "$HERDR" "$@"
