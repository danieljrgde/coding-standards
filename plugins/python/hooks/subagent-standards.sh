#!/bin/sh
# When a subagent starts: give it the core standards, if the main session has them.
# Claude Code ignores plain text from this event, so the file is wrapped in JSON.

. "$CLAUDE_PLUGIN_ROOT/hooks/common.sh"

[ -f "$state.loaded" ] || exit 0

printf '{"hookSpecificOutput": {"hookEventName": "SubagentStart", "additionalContext": %s}}\n' \
    "$(json_string < "$CLAUDE_PLUGIN_ROOT/core.md")"
