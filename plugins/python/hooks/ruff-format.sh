#!/bin/sh
# After Claude edits a Python file: format it.

. "$CLAUDE_PLUGIN_ROOT/hooks/common.sh"

file=$(field file_path)
case $file in
    "$PWD"/*.py | "$PWD"/*.pyi) file=${file#"$PWD"/} ;;
    *) exit 0 ;;
esac

before=$(cat "$snapshot.before" 2>/dev/null)
[ -n "$before" ] || exit 0
prepare_ruff || exit 0

# Code that doesn't parse yet can't be formatted. ruff-check.sh reports it if it stays that way.
is_safe_to_format "$file" "$file" && run_ruff format --quiet "$file" 2>/dev/null
exit 0
