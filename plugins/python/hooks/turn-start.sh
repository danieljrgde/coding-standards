#!/bin/sh
# When a message arrives: save how the code looks, so the final checks can tell what Claude changed.
# Also load the core standards, if Python only comes up now.

. "$CLAUDE_PLUGIN_ROOT/hooks/common.sh"

# After an interrupted turn, keep the older snapshot, because that work hasn't been checked yet.
if [ ! -s "$snapshot.before" ] || [ -f "$snapshot.checked" ]; then
    take_snapshot > "$snapshot.before"
    rm -f "$snapshot.checked"
fi
rm -f "$state.sent-back" "$state.reminded" "$state.docs-checked"
field prompt | grep -oE '^/python:[a-z]+' | cut -c 2- >> "$state.skills" # a skill the user starts

[ -f "$state.loaded" ] && exit 0
if has_python || field prompt | grep -qiE '\bpython\b|\.py\b'; then
    load_standards
fi
