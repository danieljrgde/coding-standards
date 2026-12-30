#!/bin/sh
# When a message arrives: note the time, so the final checks can tell what changed during this turn.
# Also load the core standards, if Python only comes up now.

. "$CLAUDE_PLUGIN_ROOT/hooks/common.sh"

touch "$state"
rm -f "$state.sent-back"

[ -f "$state.loaded" ] && exit 0
if has_python || field prompt | grep -qiE '\bpython\b|\.py\b'; then
    load_standards
fi
