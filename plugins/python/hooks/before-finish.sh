#!/bin/sh
# Before Claude finishes: run the checks if Python code or a settings file changed since the user's message.
# Sends Claude back at most twice per turn. After that, it shows the user what's left.
# Once the checks pass, it asks Claude to look at the documentation, at most once per turn.

. "$CLAUDE_PLUGIN_ROOT/hooks/common.sh"

before=$(cat "$snapshot.before" 2>/dev/null) # saved by turn-start.sh
[ -n "$before" ] || exit 0
after=$(take_snapshot)
export before after

touch "$snapshot.checked" # lets the next turn start from a new snapshot
[ "$before" != "$after" ] || exit 0

touch "$state.left" # findings the user has already been shown
findings=$(
    for check in ruff-check ty-check weakened-rules; do
        printf '%s' "$input" | sh "$CLAUDE_PLUGIN_ROOT/hooks/$check.sh"
    done | new_findings "$state.left"
)
if [ -z "$findings" ]; then
    [ -f "$state.docs-checked" ] && exit 0
    request=$(printf '%s' "$input" | sh "$CLAUDE_PLUGIN_ROOT/hooks/docs-check.sh")
    [ -n "$request" ] || exit 0
    touch "$state.docs-checked"
    rm -f "$snapshot.checked"
    printf '%s\n' "$request" >&2
    exit 2
fi

shown=$(printf '%s\n' "$findings" | head -n 50)
total=$(printf '%s\n' "$findings" | wc -l | tr -d ' ')
[ "$total" -gt 50 ] && shown="$shown
... and $((total - 50)) more"

sent_back=$(cat "$state.sent-back" 2>/dev/null || echo 0)
if [ "$sent_back" -ge 2 ]; then
    printf '%s\n' "$findings" >> "$state.left"
    message=$(printf '%s\n' "Claude finished with these findings still open:" "$shown" | json_string)
    printf '{"systemMessage": %s}\n' "$message"
    exit 0
fi
echo $((sent_back + 1)) > "$state.sent-back"
rm -f "$snapshot.checked"

printf '%s\n' "The Python checks found the problems below." \
    "Fix the ones you caused, without suppressing them. Mention the others in your reply." \
    "$shown" >&2
exit 2
