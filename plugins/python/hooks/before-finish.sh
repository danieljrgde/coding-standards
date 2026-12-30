#!/bin/sh
# Before Claude finishes: run the checks if this turn changed Python or its configuration.
# Sends Claude back at most twice per turn. After that, it shows the user what's left.

. "$CLAUDE_PLUGIN_ROOT/hooks/common.sh"

[ -n "$(edited -name '*.py' -o -name '*.pyi' -o -name ruff.toml -o -name .ruff.toml \
    -o -name ty.toml -o -name pytest.toml -o -name pyproject.toml)" ] || exit 0

touch "$state.left" # findings the user has already been shown
findings=$(
    for check in ruff-check ty-check weakened-rules; do
        printf '%s' "$input" | sh "$CLAUDE_PLUGIN_ROOT/hooks/$check.sh"
    done | new_findings "$state.left"
)
[ -n "$findings" ] || exit 0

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

printf '%s\n' "The Python checks found the problems below." \
    "Fix the ones you caused, without suppressing them. Mention the others in your reply." \
    "$shown" >&2
exit 2
