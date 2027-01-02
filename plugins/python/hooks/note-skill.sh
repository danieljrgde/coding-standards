#!/bin/sh
# After Claude loads one of this plugin's skills: note it, so remind-skills.sh doesn't ask for it.

. "$CLAUDE_PLUGIN_ROOT/hooks/common.sh"

[ -z "$(field agent_id)" ] || exit 0 # a subagent's skills aren't in the main conversation
case $(field skill) in
    python:*) field skill >> "$state.skills" ;;
esac
exit 0
