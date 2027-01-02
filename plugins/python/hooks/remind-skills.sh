#!/bin/sh
# After Claude edits files or runs a command: if that changed Python code in a way that a skill covers,
# and the skill isn't loaded, ask Claude to load it. At most once per user message.
# It looks at the code and not at the tool, because scripts change code too.
# If this is the first Python of the session, it also loads the core standards.

. "$CLAUDE_PLUGIN_ROOT/hooks/common.sh"

[ ! -f "$state.reminded" ] && [ -z "$(field agent_id)" ] || exit 0
before=$(cat "$snapshot.before" 2>/dev/null)
[ -n "$before" ] || exit 0
after=$(take_snapshot)
[ "$before" != "$after" ] || exit 0

# Print the skills that the change calls for. Small edits inside a function call for none.
skills_that_fit() {
    changes --name-status --diff-filter=AR "$before" "$after" -- '*.py' '*.pyi' |
        awk -F '\t' '$NF !~ /(^|\/)(tests?\/|test_|conftest\.py)|_test\.py$/ { print "python:organization"; exit }'
    changes --unified=0 "$before" "$after" -- '*.py' '*.pyi' | awk '
        /^diff --git / { in_header = 1; next }
        in_header && /^\+\+\+ / { is_test = /\/(tests?\/|test_|conftest\.py)|_test\.py$/; next }
        /^@@ / { in_header = 0; next }
        in_header || !/^\+/ { next }
        /^\+[ \t]*(async +)?def |^\+[ \t]*class / { print is_test ? "python:testing" : "python:design" }
        !is_test && /^\+[ \t]*(except|raise)[ :(]|logging\.|logger\.|subprocess\.|os\.environ|[^a-z_.]open\(/ {
            print "python:robustness"
        }
    '
}

touch "$state.skills"
missing=$(skills_that_fit | sort -u | grep -vxF -f "$state.skills")
[ -n "$missing" ] || exit 0
touch "$state.reminded"

[ -f "$state.loaded" ] || standards=$(load_standards)
message="${standards:+$standards

}The Python code changed in a way that these skills cover, and they aren't loaded: $(echo $missing).
Load them with the Skill tool now, before you continue. Then compare what you already wrote with them."
grep -qxF python:testing "$state.skills" || case $missing in
    *python:testing*) ;;
    *) message="$message Load python:testing before you write tests." ;;
esac
printf '{"hookSpecificOutput": {"hookEventName": "PostToolUse", "additionalContext": %s}}\n' \
    "$(printf '%s' "$message" | json_string)"
